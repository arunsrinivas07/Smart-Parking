import json
from typing import Dict, Any
from langgraph.graph import StateGraph, END
from langchain_groq import ChatGroq

from state import AgentState
from model_loader import MODEL
from tools import (
    search_parking, check_weather, analyze_traffic, calculate_pricing,
)


def make_llm():
   
    return ChatGroq(model="openai/gpt-oss-120b", temperature=0.2, groq_api_key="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")


def plan_node(state: AgentState) -> AgentState:
    llm = make_llm()
    sys = "You decide which tools to run. Return strict JSON only."
    user = f"""User message: {state.get('user_message','')}

Extract:
- intent: FIND_PARKING | PRICE_INQUIRY | BOOKING_REQUEST | GENERAL_QUESTION
- location: string or null
- preferences: object possibly with keys cctv, covered, ev, max_price
- need_search, need_weather, need_traffic, need_pricing: booleans

Return JSON like:
{{"intent":"FIND_PARKING","location":"Muthialpet","preferences":{{"cctv":true,"ev":false,"max_price":100}},"need_search":true,"need_weather":true,"need_traffic":true,"need_pricing":false}}"""
    out = llm.invoke([("system", sys), ("user", user)]).content
    try:
        data = json.loads(out)
    except Exception:
        data = {
            "intent": "GENERAL_QUESTION",
            "location": None,
            "preferences": {},
            "need_search": True,
            "need_weather": False,
            "need_traffic": False,
            "need_pricing": False
        }
    
    text = (state.get('user_message') or '').lower()
    is_booking = (data.get('intent') == 'BOOKING_REQUEST')
    mentions_weather = any(k in text for k in ['weather','rain','hot','storm','sunny','temperature'])
    mentions_traffic = any(k in text for k in ['traffic','rush','delay','jam','congestion'])
    if is_booking:
        data['need_search'] = True
        data['need_weather'] = True
        data['need_traffic'] = True
     
    if mentions_weather:
        data['need_weather'] = True
    if mentions_traffic:
        data['need_traffic'] = True
    state.update({
        "intent": data.get("intent"),
        "location": data.get("location"),
        "preferences": data.get("preferences", {}),
        "need_search": bool(data.get("need_search", True)),
        "need_weather": bool(data.get("need_weather", False)),
        "need_traffic": bool(data.get("need_traffic", False)),
        "need_pricing": bool(data.get("need_pricing", False)),
        "tool_results": []
    })
    if "tool_results" not in state or state["tool_results"] is None:
        state["tool_results"] = []
    state["tool_results"].append({
        "tool": "plan",
        "args": {"location": state.get("location"), "preferences": state.get("preferences", {})},
        "result": {
            "intent": state.get("intent"),
            "need_search": state.get("need_search"),
            "need_weather": state.get("need_weather"),
            "need_traffic": state.get("need_traffic"),
            "need_pricing": state.get("need_pricing")
        }
    })
    return state


def search_node(state: AgentState) -> AgentState:
    prefs = state.get("preferences") or {}
    res = search_parking(state.get("location"), prefs)
    state["parking_spots"] = res
    if "tool_results" not in state or state["tool_results"] is None:
        state["tool_results"] = []
    state["tool_results"].append({
        "tool": "search_parking",
        "args": {"location": state.get("location"), "preferences": prefs},
        "result": res
    })
    return state


def weather_node(state: AgentState) -> AgentState:
    loc = state.get("location") or "Puducherry"
    res = check_weather(loc)
    state["weather"] = res
    if "tool_results" not in state or state["tool_results"] is None:
        state["tool_results"] = []
    state["tool_results"].append({
        "tool": "check_weather",
        "args": {"location": loc},
        "result": res
    })
    return state


def traffic_node(state: AgentState) -> AgentState:
    loc = state.get("location") or "Puducherry"
    res = analyze_traffic(loc)
    state["traffic"] = res
    if "tool_results" not in state or state["tool_results"] is None:
        state["tool_results"] = []
    state["tool_results"].append({
        "tool": "analyze_traffic",
        "args": {"location": loc},
        "result": res
    })
    return state


def pricing_node(state: AgentState) -> AgentState:
    spots = (state.get("parking_spots") or {}).get("top_spots") or []
    if not spots:
        state["pricing"] = {"success": False, "message": "No spots to price"}
        return state
    weather = state.get("weather") or {}
    traffic = state.get("traffic") or {}
    res = calculate_pricing(spots, weather, traffic)
    state["pricing"] = res
    if "tool_results" not in state or state["tool_results"] is None:
        state["tool_results"] = []
    state["tool_results"].append({
        "tool": "calculate_pricing",
        "args": {"num_spots": len(spots)},
        "result": res
    })
    return state


def respond_node(state: AgentState) -> AgentState:
    llm = make_llm()
    top_spots = (state.get("parking_spots") or {}).get("top_spots") or []
    tool_summary = json.dumps(state.get("tool_results", []), ensure_ascii=False)
    sys = "You are a helpful parking assistant. Be concise and practical."
    user = f"""User asked: {state.get('user_message','')}

Tool results summary:
{tool_summary}

Top candidates (first 3):
{json.dumps(top_spots[:3], ensure_ascii=False)}

Write a short, helpful recommendation with prices, amenities, and next steps."""
    content = llm.invoke([("system", sys), ("user", user)]).content
    state["final_response"] = content
    return state


def build_graph():
    MODEL.load()
    g = StateGraph(AgentState)

    g.add_node("plan", plan_node)
    g.add_node("search", search_node)
    g.add_node("weather", weather_node)
    g.add_node("traffic", traffic_node)
    g.add_node("pricing", pricing_node)
    g.add_node("respond", respond_node)

    g.set_entry_point("plan")

     
    def after_plan(state: AgentState):
        if state.get("need_search", True):
            return "search"
        if state.get("need_weather"):
            return "weather"
        if state.get("need_traffic"):
            return "traffic"
        if state.get("need_pricing"):
            return "pricing"
        return "respond"

    def after_search(state: AgentState):
        if state.get("need_weather"):
            return "weather"
        if state.get("need_traffic"):
            return "traffic"
        if state.get("need_pricing"):
            return "pricing"
        return "respond"

    def after_weather(state: AgentState):
        if state.get("need_traffic"):
            return "traffic"
        if state.get("need_pricing"):
            return "pricing"
        return "respond"

    def after_traffic(state: AgentState):
        if state.get("need_pricing"):
            return "pricing"
        return "respond"

    g.add_conditional_edges("plan", after_plan, {"search": "search", "weather": "weather", "traffic": "traffic", "pricing": "pricing", "respond": "respond"})
    g.add_conditional_edges("search", after_search, {"weather": "weather", "traffic": "traffic", "pricing": "pricing", "respond": "respond"})
    g.add_conditional_edges("weather", after_weather, {"traffic": "traffic", "pricing": "pricing", "respond": "respond"})
    g.add_conditional_edges("traffic", after_traffic, {"pricing": "pricing", "respond": "respond"})

    g.add_edge("pricing", "respond")
    g.add_edge("respond", END)
    return g.compile()


