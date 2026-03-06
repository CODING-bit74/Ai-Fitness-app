from bson import ObjectId
from pydantic import BaseModel, Field, EmailStr, ConfigDict, GetCoreSchemaHandler, GetJsonSchemaHandler
from pydantic_core import CoreSchema, core_schema
from typing import Optional, Any
from datetime import datetime
from pydantic.json_schema import JsonSchemaValue

class PyObjectId(ObjectId):
    @classmethod
    def __get_pydantic_core_schema__(
        cls, _source_type: Any, _handler: GetCoreSchemaHandler
    ) -> CoreSchema:
        return core_schema.json_or_python_schema(
            json_schema=core_schema.str_schema(),
            python_schema=core_schema.union_schema([
                core_schema.is_instance_schema(ObjectId),
                core_schema.chain_schema([
                    core_schema.str_schema(),
                    core_schema.no_info_plain_validator_function(cls.validate),
                ]),
            ]),
            serialization=core_schema.plain_serializer_function_ser_schema(
                lambda v: str(v),
                return_schema=core_schema.str_schema(),
                when_used='always',
            ),
        )

    @classmethod
    def validate(cls, v):
        if not ObjectId.is_valid(v):
            raise ValueError("Invalid ObjectId")
        return ObjectId(v)

    @classmethod
    def __get_pydantic_json_schema__(
        cls, _core_schema: CoreSchema, handler: GetJsonSchemaHandler
    ) -> JsonSchemaValue:
        return handler(core_schema.str_schema())

class MongoBaseModel(BaseModel):
    id: PyObjectId = Field(default_factory=PyObjectId, alias="_id")

    model_config = ConfigDict(
        populate_by_name=True,
        arbitrary_types_allowed=True,
    )

class UserDB(MongoBaseModel):
    email: EmailStr
    hashed_password: str
    name: Optional[str] = None
    age: Optional[int] = None
    weight: Optional[float] = None
    target_weight: Optional[float] = None
    start_weight: Optional[float] = None
    weight_unit: Optional[str] = None
    height: Optional[int] = None
    height_unit: Optional[str] = None
    primary_goal: Optional[str] = None
    level: int = 1
    xp: int = 0
    bio: Optional[str] = "AI Fitness Enthusiast | Pushing boundaries every day."
    avatar_url: Optional[str] = None
    active_coach_id: str = "veer"
    push_notifications: bool = True
    email_alerts: bool = False
    settings_language: str = "English"
    units: str = "Metric"
    share_activity: bool = True
    show_progress_publicly: bool = False
    personalized_ads: bool = False
    unlocked_achievements: list[str] = Field(default_factory=list)
    ai_credits: int = 15
    current_plan: str = "free_15"
    last_credit_reset_date: str = Field(default_factory=lambda: datetime.utcnow().strftime("%Y-%m-%d"))
    is_active: bool = True
    created_at: datetime = Field(default_factory=datetime.utcnow)

class WorkoutDB(MongoBaseModel):
    user_id: str
    title: str
    description: Optional[str] = None
    exercises: str
    created_at: datetime = Field(default_factory=datetime.utcnow)

class DietPlanDB(MongoBaseModel):
    user_id: str
    title: str
    meals: str
    created_at: datetime = Field(default_factory=datetime.utcnow)

class ProgressDB(MongoBaseModel):
    user_id: str
    weight: Optional[float] = None
    notes: Optional[str] = None
    created_at: datetime = Field(default_factory=datetime.utcnow)

class ChatHistoryDB(MongoBaseModel):
    user_id: str
    role: str
    content: str
    created_at: datetime = Field(default_factory=datetime.utcnow)

class DailyActivityDB(MongoBaseModel):
    user_id: str
    steps: int = 0
    calories_burned: int = 0
    heart_rate: int = 0
    calories_consumed: int = 0
    protein_g: float = 0.0
    carbs_g: float = 0.0
    fats_g: float = 0.0
    workout_completed: bool = False
    exercises_done: int = 0
    duration_minutes: int = 0
    exercises: list[dict[str, Any]] = []
    date: str = Field(default_factory=lambda: datetime.utcnow().strftime("%Y-%m-%d"))
    created_at: datetime = Field(default_factory=datetime.utcnow)

class BodyScanDB(MongoBaseModel):
    user_id: str
    weight_kg: float = 75.0
    body_fat_percentage: float = 20.0
    muscle_mass_kg: float = 60.0
    posture_score: int = 80
    fitness_score: int = 75
    summary: str = ""
    suggestion: str = ""
    created_at: datetime = Field(default_factory=datetime.utcnow)

class FoodScanDB(MongoBaseModel):
    user_id: str
    food_name: str
    calories: int
    protein_g: float
    carbs_g: float
    fats_g: float
    created_at: datetime = Field(default_factory=datetime.utcnow)

class NotificationDB(MongoBaseModel):
    user_id: str
    title: str
    message: str
    type: str  # e.g., 'achievement', 'insight', 'reminder', 'level_up'
    is_unread: bool = True
    icon_name: str = 'notifications'
    color_hex: str = '#00F2FF'
    created_at: datetime = Field(default_factory=datetime.utcnow)
