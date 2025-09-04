import joblib


class ModelBundle:
    def __init__(self):
        self.model = None
        self.scaler = None
        self.loaded = False

    def load(self, model_path: str = "parking_spot_model_with_ev.pkl", scaler_path: str = "parking_scaler_with_ev.pkl") -> None:
        try:
            self.model = joblib.load(model_path)
            self.scaler = joblib.load(scaler_path)
            self.loaded = True
            print("✅ LangGraph Agent: ML Model loaded")
        except Exception as e:
            print(f"⚠️ LangGraph Agent: model load failed: {e}")
            self.loaded = False


MODEL = ModelBundle()




