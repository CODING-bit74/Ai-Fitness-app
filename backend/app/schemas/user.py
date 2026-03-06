from pydantic import BaseModel, EmailStr, ConfigDict, Field
from typing import Optional, Dict, Any
from datetime import datetime
from app.models.mongodb_models import PyObjectId

class UserBase(BaseModel):
    email: EmailStr
    name: Optional[str] = None
    age: Optional[int] = None
    weight: Optional[float] = None
    target_weight: Optional[float] = None
    start_weight: Optional[float] = None
    body_fat: Optional[float] = None
    active_coach_id: Optional[str] = "veer"
    weight_unit: Optional[str] = None
    height: Optional[int] = None
    height_unit: Optional[str] = None
    primary_goal: Optional[str] = None
    level: Optional[int] = 1
    xp: Optional[int] = 0
    bio: Optional[str] = None
    avatar_url: Optional[str] = None
    push_notifications: Optional[bool] = True
    email_alerts: Optional[bool] = False
    settings_language: Optional[str] = "English"
    units: Optional[str] = "Metric"
    unlocked_achievements: list[str] = []
    ai_credits: Optional[int] = 15
    current_plan: Optional[str] = "free_15"

class UserCreate(UserBase):
    password: str

class OnboardingProfile(BaseModel):
    age: int
    weight: float
    weight_unit: str
    height: int
    height_unit: str
    primary_goal: str

class UserResponse(UserBase):
    id: PyObjectId = Field(alias="_id")

    is_active: bool
    created_at: datetime

    model_config = ConfigDict(
        from_attributes=True,
        populate_by_name=True
    )

class UserHomeResponse(BaseModel):
    name: str
    avatar_url: Optional[str] = None
    level: int = 1
    daily_stats: Dict[str, Any]
    recommendation: Dict[str, Any]
    diet_stats: Dict[str, Any]
    featured_workout: Dict[str, Any]
    active_coach: Optional[Dict[str, Any]] = None
    achievements: list[str] = []
    ai_credits: int = 15
    current_plan: str = "free_15"
