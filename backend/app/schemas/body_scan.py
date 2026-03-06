from pydantic import BaseModel, Field
from datetime import datetime
from typing import Optional

class BodyScanResult(BaseModel):
    weight_kg: float = Field(..., description="Estimated body weight in kg")
    body_fat_percentage: float = Field(..., description="Estimated body fat percentage")
    muscle_mass_kg: float = Field(..., description="Estimated lean muscle mass in kg")
    posture_score: int = Field(..., description="Posture score out of 100")
    fitness_score: int = Field(..., description="Overall fitness score out of 100")
    summary: str = Field("", description="AI analysis summary")
    suggestion: str = Field("", description="AI fitness goal suggestion")
    
class BodyScanResponse(BaseModel):
    success: bool
    data: Optional[BodyScanResult] = None
    message: str = ""
    created_at: Optional[datetime] = None
