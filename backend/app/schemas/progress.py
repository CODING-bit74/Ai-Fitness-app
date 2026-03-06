from pydantic import BaseModel
from typing import Optional, List, Dict, Any
from datetime import datetime

class ProgressCreate(BaseModel):
    weight: Optional[float] = None
    notes: Optional[str] = None

class ProgressResponse(ProgressCreate):
    id: Optional[str] = None
    user_id: str
    created_at: datetime

    class Config:
        from_attributes = True

class ProgressScreenResponse(BaseModel):
    name: str
    level: int
    xp: int
    xp_to_next: int
    streak: int
    streak_history: List[str] # List of dates like "2026-03-01"
    analytics: Dict[str, Any]
    ai_insight: str
    weight_history: List[Dict[str, Any]]
    badges: List[Dict[str, Any]]
    recent_activity: List[Dict[str, Any]]
