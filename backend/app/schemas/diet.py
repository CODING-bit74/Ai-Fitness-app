from pydantic import BaseModel
from typing import List

class MacroBreakdown(BaseModel):
    protein: int
    carbs: int
    fats: int

class MealItem(BaseModel):
    name: str
    type: str # Breakfast, Lunch, Dinner, Snack
    calories: int
    protein: int
    description: str

class DietPlanResponse(BaseModel):
    plan_name: str
    total_calories: int
    macros: MacroBreakdown
    meals: List[MealItem]

class DietPlanHistoryItem(DietPlanResponse):
    id: str
    created_at: str # ISO Format
