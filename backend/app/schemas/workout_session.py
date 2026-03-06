from pydantic import BaseModel, ConfigDict
from typing import List, Optional

class ExerciseItem(BaseModel):
    name: str
    sets: int
    reps: int
    rest_seconds: int
    calories_estimate: int
    
class WorkoutPlanResponse(BaseModel):
    workout_name: str
    total_duration: int
    estimated_calories: int
    exercises: List[ExerciseItem]

class WorkoutCompletionRequest(BaseModel):
    duration_minutes: int
    calories_burned: int
    exercises_done: int
    exercises: List[ExerciseItem] = []

    model_config = ConfigDict(
        populate_by_name=True,
        arbitrary_types_allowed=True,
    )
