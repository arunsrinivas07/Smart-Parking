from typing import TypedDict, List, Dict, Any, Optional


class AgentState(TypedDict, total=False):
    user_message: str
    intent: str
    location: Optional[str]
    preferences: Dict[str, Any]

    need_search: bool
    need_weather: bool
    need_traffic: bool
    need_pricing: bool

    tool_results: List[Dict[str, Any]]
    parking_spots: Dict[str, Any]
    weather: Dict[str, Any]
    traffic: Dict[str, Any]
    pricing: Dict[str, Any]

    final_response: str




