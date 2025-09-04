import requests
import pandas as pd
from datetime import datetime
from typing import Dict, Any, List, Optional

from supabase_client import get_supabase
from model_loader import MODEL


def _normalize_location_candidates(location: Optional[str]) -> List[str]:
    if not location:
        return []
    raw = location.strip()
    # Split by comma and other common delimiters, keep meaningful tokens
    parts: List[str] = []
    for token in [t.strip() for t in raw.replace("|", ",").replace("/", ",").replace("-", ",").split(",")]:
        if token:
            parts.append(token)
    # Deduplicate while preserving order
    seen = set()
    candidates: List[str] = []
    for p in [raw] + parts:
        key = p.lower()
        if len(key) >= 3 and key not in seen:
            candidates.append(p)
            seen.add(key)
    # City-level fallback
    if all("puducherry" not in c.lower() for c in candidates):
        candidates.append("Puducherry")
    return candidates


def get_parking_data(area: Optional[str] = None):
    sb = get_supabase()
    q = sb.table("parking_spots").select("*")
    if area:
        q = q.ilike("area", f"%{area}%")
    spots = q.execute().data
    availability = sb.table("availability").select("*").execute().data
    prices = sb.table("dynamic_prices").select("*").execute().data
    return spots, availability, prices


def process_parking(spots, availability, prices, preferences: Dict[str, Any]):
    if not spots:
        return pd.DataFrame()
    df = pd.DataFrame(spots)
    df_av = pd.DataFrame(availability) if availability else pd.DataFrame()
    df_pr = pd.DataFrame(prices) if prices else pd.DataFrame()

    if not df_av.empty:
        df = df.merge(df_av, on="spot_id", how="left")
    if not df_pr.empty:
        df = df.merge(df_pr, on="spot_id", how="left")
        if "price_hourly" in df.columns:
            df["price_per_hour"] = df["price_hourly"]

    if preferences.get("cctv"):
        df = df[df["cctv"] == True]
    if preferences.get("covered"):
        df = df[df["covered"] == True]
    if preferences.get("ev"):
        df = df[df["ev"] == True]
    if preferences.get("max_price") is not None:
        df = df[df["price_per_hour"] <= preferences["max_price"]]
    if "is_available" in df.columns:
        df = df[df["is_available"] == True]
    return df


def simple_rank(df: pd.DataFrame) -> pd.DataFrame:
    if df.empty:
        return df
    df = df.copy()
    df["simple_score"] = 0.0
    if "price_per_hour" in df.columns:
        mx = df["price_per_hour"].max() if df["price_per_hour"].max() > 0 else 100
        df["simple_score"] += (mx - df["price_per_hour"]) / mx * 30
    if "rating" in df.columns:
        df["simple_score"] += df["rating"] * 10
    if "distance_to_user" in df.columns:
        md = df["distance_to_user"].max() if df["distance_to_user"].max() > 0 else 10
        df["simple_score"] += (md - df["distance_to_user"]) / md * 20
    for k in ["cctv", "covered", "ev"]:
        if k in df.columns:
            df["simple_score"] += df[k].astype(int) * (10 if k != "ev" else 5)
    return df.sort_values("simple_score", ascending=False)


def ml_rank(df: pd.DataFrame) -> pd.DataFrame:
    if df.empty or not MODEL.loaded:
        return simple_rank(df)
    cols = [
        "lat","lon","cctv","covered","length_m","width_m",
        "price_per_hour","price_per_day","price_per_month",
        "distance_to_user","traffic_eta","rating",
        "is_available","available_hours","ev","peak_area"
    ]
    df = df.copy()
    for c in cols:
        if c not in df.columns:
            if c in ["cctv","covered","ev","peak_area","is_available"]:
                df[c] = True if c == "is_available" else False
            else:
                df[c] = 0
    for c in ["cctv","covered","ev","peak_area","is_available"]:
        df[c] = df[c].astype(int)
    if "available_hours" not in df.columns:
        df["available_hours"] = 8
    try:
        X = MODEL.scaler.transform(df[cols])
        df["ml_score"] = MODEL.model.predict(X)
        return df.sort_values("ml_score", ascending=False)
    except Exception:
        return simple_rank(df)


def search_parking(location: Optional[str], preferences: Dict[str, Any]) -> Dict[str, Any]:
    candidates = _normalize_location_candidates(location)
    last_filtered = None
    total_found = 0
    used_area = location

    for candidate in candidates or [location]:
        spots, av, pr = get_parking_data(candidate)
        filtered = process_parking(spots, av, pr, preferences or {})
        if not filtered.empty:
            ranked = ml_rank(filtered)
            total_found = len(ranked)
            used_area = candidate
            break
        last_filtered = filtered
        ranked = filtered

    if ranked is None:
        return {"success": False, "location": location, "message": "No results"}

    if ranked.empty:
        return {
            "success": False,
            "location": location,
            "normalized_location": candidates,
            "message": "No results"
        }

    top = ranked.head(5).to_dict("records")
    return {
        "success": True,
        "location": location,
        "normalized_location": candidates,
        "matched_area": used_area,
        "total_spots_found": total_found,
        "top_spots": top,
        "preferences_applied": preferences or {}
    }


def check_weather(location: str = "Puducherry") -> Dict[str, Any]:
    lat, lon = 11.9134, 79.6711
    url = f"https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}&current=temperature_2m,relative_humidity_2m,precipitation,weather_code&timezone=Asia/Kolkata"
    try:
        r = requests.get(url, timeout=10).json()
        cur = r.get("current", {})
        temp = cur.get("temperature_2m", 25)
        hum = cur.get("relative_humidity_2m", 60)
        prcp = cur.get("precipitation", 0)
        code = cur.get("weather_code", 0)
        if prcp > 0:
            cond, mul = "Rainy", 1.3
        elif code > 80:
            cond, mul = "Stormy", 1.5
        elif temp > 35:
            cond, mul = "Very Hot", 1.15
        else:
            cond, mul = "Clear", 1.0
        return {
            "success": True, "location": location,
            "temperature_c": temp, "humidity": hum,
            "precipitation": prcp, "condition": cond,
            "price_multiplier": mul,
            "recommendation": f"Weather is {cond.lower()}, prices adjusted by {int((mul-1)*100)}%"
        }
    except Exception as e:
        return {"success": False, "error": str(e), "price_multiplier": 1.0}


def analyze_traffic(location: str = "Puducherry") -> Dict[str, Any]:
    h = datetime.now().hour
    if 8 <= h <= 10 or 17 <= h <= 19:
        lvl, mul, delay = "Heavy", 1.25, 15
    elif 11 <= h <= 16:
        lvl, mul, delay = "Moderate", 1.1, 5
    else:
        lvl, mul, delay = "Light", 1.0, 0
    return {
        "success": True, "location": location,
        "traffic_level": lvl, "price_multiplier": mul,
        "estimated_delay_minutes": delay,
        "peak_hours": h in [8,9,10,17,18,19],
        "recommendation": f"Traffic is {lvl.lower()}, delay {delay}m, prices +{int((mul-1)*100)}%"
    }


def calculate_pricing(base_spots: List[Dict[str, Any]], weather_data: Dict[str, Any], traffic_data: Dict[str, Any]) -> Dict[str, Any]:
    if not base_spots:
        return {"success": False, "message": "No spots for pricing"}
    wm = weather_data.get("price_multiplier", 1.0) if weather_data else 1.0
    tm = traffic_data.get("price_multiplier", 1.0) if traffic_data else 1.0
    cm = wm * tm
    adjusted = []
    for s in base_spots:
        p = s.get("price_per_hour", 50)
        ap = round(p * cm, 2)
        x = s.copy()
        x["original_price"] = p
        x["adjusted_price"] = ap
        x["price_increase"] = round(ap - p, 2)
        x["price_increase_percent"] = round(((ap/p)-1)*100, 1) if p else 0
        adjusted.append(x)
    return {
        "success": True, "weather_multiplier": wm, "traffic_multiplier": tm,
        "combined_multiplier": cm, "total_spots_adjusted": len(adjusted),
        "adjusted_spots": adjusted
    }


def get_preferences_default() -> Dict[str, Any]:
    return {
        "preferred_areas": [],
        "max_price_per_hour": 150,
        "requires_cctv": False,
        "requires_covered": False,
        "requires_ev": False,
        "preferred_distance": 2.0
    }


def book_parking(spot_id: int, duration_hours: int = 2) -> Dict[str, Any]:
    return {
        "success": True,
        "spot_id": spot_id,
        "duration_hours": duration_hours,
        "booking_recommendation": {
            "action": "Contact parking facility directly",
            "estimated_cost": f"₹{50 * duration_hours} for {duration_hours} hours",
            "booking_steps": [
                "Call parking facility",
                "Confirm availability",
                "Provide vehicle details",
                "Make payment",
                "Get confirmation"
            ]
        }
    }


