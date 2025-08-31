import pandas as pd
import numpy as np
from geopy.distance import geodesic
from sklearn.ensemble import RandomForestRegressor
from sklearn.preprocessing import StandardScaler
import joblib

# -----------------------------
# 1️⃣ Load Dataset
# -----------------------------
df = pd.read_csv("dummy_parking_puducherry.csv")

# -----------------------------
# 2️⃣ Simulate historical 'chosen' target
# -----------------------------
# Random target (1 = chosen, 0 = not chosen)
np.random.seed(42)
df['chosen'] = np.random.choice([0, 1], size=len(df))

# -----------------------------
# 3️⃣ Preprocess Features
# -----------------------------
# Encode boolean features
for col in ['has_ev_charging','has_shelter','has_cctv','is_premium']:
    df[col] = df[col].astype(int)

# User reference location (example)
user_lat, user_lon = 11.95, 79.80

# Compute distance to user
df['distance'] = df.apply(lambda row: geodesic(
    (user_lat, user_lon), (row['latitude'], row['longitude'])
).km, axis=1)

# Features and target
feature_cols = ['distance','has_ev_charging','has_shelter','has_cctv','is_premium','price_per_unit']
X = df[feature_cols]
y = df['chosen']

# Scale features
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

# -----------------------------
# 4️⃣ Train Model
# -----------------------------
model = RandomForestRegressor(n_estimators=100, random_state=42)
model.fit(X_scaled, y)

# -----------------------------
# 5️⃣ Save Model and Scaler
# -----------------------------
joblib.dump(model, "parking_model.pkl")
joblib.dump(scaler, "parking_scaler.pkl")

print("✅ Model and scaler saved successfully!")
