from pydantic import BaseModel, ConfigDict
from datetime import datetime
from typing import Optional

class FoodScanResult(BaseModel):
    food_name: str
    calories: int
    protein_g: float
    carbs_g: float
    fats_g: float

class FoodScanResponse(BaseModel):
    success: bool
    data: Optional[FoodScanResult] = None
    message: str
    created_at: Optional[datetime] = None

    model_config = ConfigDict(populate_by_name=True)

class FoodSearchRequest(BaseModel):
    query: str

class FoodSearchResponse(BaseModel):
    success: bool
    results: list[FoodScanResult]
    message: str

class ManualFoodEntryRequest(BaseModel):
    food_name: str
    calories: int
    protein_g: float
    carbs_g: float
    fats_g: float

class ManualFoodEntryResponse(BaseModel):
    success: bool
    data: FoodScanResult
    message: str
    created_at: Optional[datetime] = None

    model_config = ConfigDict(populate_by_name=True)
