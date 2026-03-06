from pydantic import BaseModel
from typing import List, Dict, Any, Optional

class WorkoutScreenResponse(BaseModel):
    featured_workout: Dict[str, Any]
    recommendation: str
    recent_history: List[Dict[str, Any]]
    library_stats: List[Dict[str, Any]]
