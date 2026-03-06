import os
import shutil
from fastapi import APIRouter, Depends, UploadFile, File, Form, HTTPException
from app.models.mongodb_models import UserDB
from app.routes.deps import get_current_active_user
from app.services.vision_service import process_exercise_video
from app.database.session import get_db
from motor.motor_asyncio import AsyncIOMotorDatabase

router = APIRouter(prefix="/vision", tags=["vision"])

@router.post("/exercise-detect")
async def detect_exercise(
    exercise_type: str = Form(...),
    video: UploadFile = File(...),
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    if exercise_type not in ["pushups", "squats"]:
        raise HTTPException(status_code=400, detail="Unsupported exercise type. Choose 'pushups' or 'squats'.")

    # Check and deduct credits for AI Video Analysis
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})

    # Save video temporarily
    temp_video_path = f"temp_{video.filename}"
    with open(temp_video_path, "wb") as buffer:
        shutil.copyfileobj(video.file, buffer)
        
    try:
        result = process_exercise_video(temp_video_path, exercise_type)
    except Exception as e:
        if os.path.exists(temp_video_path):
            os.remove(temp_video_path)
        raise HTTPException(status_code=500, detail=f"Error processing video: {str(e)}")
        
    # Clean up
    if os.path.exists(temp_video_path):
        os.remove(temp_video_path)
        
    return result
