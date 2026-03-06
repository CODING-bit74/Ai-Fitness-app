from pydantic import BaseModel
from typing import List, Optional
from .activity import ActivityResponse
from .diet import DietPlanResponse
from .workout_session import ExerciseItem

class DailyHistoryItem(BaseModel):
    date: str
    steps: int = 0
    calories_burned: int = 0
    calories_consumed: int = 0
    workout_completed: bool = False
    exercises_done: int = 0
    duration_minutes: int = 0
    exercises: List[ExerciseItem] = []
    diet_plan: Optional[DietPlanResponse] = None

class DailyHistoryResponse(BaseModel):
    history: List[DailyHistoryItem]
