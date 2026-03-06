from fastapi import APIRouter, Depends
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.database.session import get_db
from app.routes.deps import get_current_active_user
from app.models.mongodb_models import UserDB
from app.schemas.history import DailyHistoryResponse, DailyHistoryItem
from app.schemas.diet import DietPlanResponse
from typing import List
import json
from datetime import datetime, timedelta
from app.schemas.diet import MacroBreakdown, MealItem

router = APIRouter(prefix="/history", tags=["history"])

@router.get("/daily", response_model=DailyHistoryResponse)
async def get_daily_history(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    # Fetch last 30 days of activity
    cursor = db.daily_activity.find({"user_id": str(current_user.id)}).sort("date", -1).limit(60)
    activities_list = await cursor.to_list(length=60)
    activity_map = {a["date"]: a for a in activities_list}
    
    # Fetch all diet plans for the user
    diet_cursor = db.diet_plans.find({"user_id": str(current_user.id)}).sort("created_at", -1).limit(100)
    diets = await diet_cursor.to_list(length=100)
    
    # Map diets by date (approximation by created_at)
    diet_map = {}
    for d in diets:
        date_str = d["created_at"].strftime("%Y-%m-%d")
        if date_str not in diet_map: # Keep latest for that date
            try:
                meals_data = json.loads(d["meals"])
                if isinstance(meals_data, dict) and "meals" in meals_data:
                    diet_map[date_str] = meals_data
                else:
                    diet_map[date_str] = {
                        "plan_name": d.get("title", "Daily Diet Plan"),
                        "total_calories": sum(m.get("calories", 0) for m in meals_data) if isinstance(meals_data, list) else 0,
                        "macros": {"protein": 0, "carbs": 0, "fats": 0},
                        "meals": meals_data if isinstance(meals_data, list) else []
                    }
            except:
                continue

    history = []
    # Generate past 7 days (or 14) to ensure a continuous view
    today = datetime.utcnow()
    for i in range(14):
        target_date = today - timedelta(days=i)
        date_str = target_date.strftime("%Y-%m-%d")
        
        activity = activity_map.get(date_str, {})
        
        # Try to validate diet plan data if it exists
        diet_data = diet_map.get(date_str)
        valid_diet = None
        if diet_data:
            try:
                valid_diet = DietPlanResponse(**diet_data)
            except Exception:
                pass

        # Build the history item
        item = DailyHistoryItem(
            date=date_str,
            steps=activity.get("steps", 0),
            calories_burned=activity.get("calories_burned", 0),
            calories_consumed=activity.get("calories_consumed", 0),
            workout_completed=activity.get("workout_completed", False),
            exercises_done=activity.get("exercises_done", 0),
            duration_minutes=activity.get("duration_minutes", 0),
            exercises=activity.get("exercises", []),
            diet_plan=valid_diet
        )
        history.append(item)
        
    return DailyHistoryResponse(history=history)
