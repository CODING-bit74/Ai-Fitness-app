from fastapi import APIRouter, Depends, HTTPException
from app.database.session import get_db
from app.models.mongodb_models import UserDB, DailyActivityDB
from app.schemas.activity import ActivityCreate, ActivityResponse
from app.routes.deps import get_current_active_user
from motor.motor_asyncio import AsyncIOMotorDatabase
from datetime import datetime

router = APIRouter(prefix="/activity", tags=["activity"])

@router.post("/log", response_model=ActivityResponse)
async def log_activity(
    activity_in: ActivityCreate,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    today = datetime.utcnow().strftime("%Y-%m-%d")
    
    # Check if activity for today already exists
    existing = await db.daily_activity.find_one({
        "user_id": str(current_user.id),
        "date": today
    })
    
    if existing:
        # Update existing - Use $set for steps/heart_rate, but $max for calories to avoid overwriting workout data
        update_data = activity_in.model_dump(exclude_unset=True)
        calories = update_data.pop("calories_burned", 0)
        
        await db.daily_activity.update_one(
            {"_id": existing["_id"]},
            {
                "$set": update_data,
                "$max": {"calories_burned": calories}
            }
        )
        updated = await db.daily_activity.find_one({"_id": existing["_id"]})
        return DailyActivityDB(**updated)
    else:
        # Create new
        new_activity = DailyActivityDB(
            user_id=str(current_user.id),
            **activity_in.model_dump()
        )
        result = await db.daily_activity.insert_one(new_activity.model_dump(by_alias=True, exclude={"id"}))
        new_activity.id = result.inserted_id
        return new_activity

@router.get("/today", response_model=ActivityResponse)
async def get_today_activity(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    today = datetime.utcnow().strftime("%Y-%m-%d")
    activity = await db.daily_activity.find_one({
        "user_id": str(current_user.id),
        "date": today
    })
    
    if not activity:
        # Return empty activity if none found
        return ActivityResponse(
            user_id=str(current_user.id),
            date=today,
            steps=0,
            calories_burned=0,
            heart_rate=0
        )
    
    return DailyActivityDB(**activity)
