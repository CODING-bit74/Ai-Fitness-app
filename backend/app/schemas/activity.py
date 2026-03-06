from pydantic import BaseModel
from typing import Optional

class ActivityCreate(BaseModel):
    steps: Optional[int] = 0
    calories_burned: Optional[int] = 0
    heart_rate: Optional[int] = 0

class ActivityResponse(ActivityCreate):
    user_id: str
    date: str
    
    class Config:
        from_attributes = True
