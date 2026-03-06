from fastapi import APIRouter, Depends, HTTPException
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.database.session import get_db
from app.routes.deps import get_current_active_user
from app.models.mongodb_models import UserDB
from app.agents.fitness_agent import FitnessAgent
from app.schemas.diet import DietPlanResponse, DietPlanHistoryItem
from typing import List
import json

router = APIRouter(prefix="/diet", tags=["Diet"])

@router.get("/generate", response_model=DietPlanResponse)
async def generate_daily_diet(
    goal: str = None,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """Generates a dynamic daily diet plan tailored to the user's profile."""
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})

    try:
        agent = FitnessAgent(db, current_user)
        diet_plan = await agent.generate_dynamic_diet(goal_override=goal)
        return DietPlanResponse(**diet_plan)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to generate diet plan: {str(e)}")

@router.post("/save")
async def save_diet_plan(
    plan: DietPlanResponse,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """Saves a generated diet plan to history."""
    try:
        from app.models.mongodb_models import DietPlanDB
        diet = DietPlanDB(
            user_id=str(current_user.id),
            title=plan.plan_name,
            meals=json.dumps(plan.model_dump()) # Store full plan as JSON string
        )
        await db.diet_plans.insert_one(diet.model_dump(by_alias=True, exclude={"id"}))
        return {"status": "success", "message": "Diet plan saved to history."}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to save diet plan: {str(e)}")

@router.get("/history", response_model=List[DietPlanHistoryItem])
async def get_diet_history(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """Retrieves all previously saved diet plans for the user."""
    cursor = db.diet_plans.find({"user_id": str(current_user.id)}).sort("created_at", -1)
    history = await cursor.to_list(length=50)
    
    results = []
    for item in history:
        try:
            plan_data = json.loads(item["meals"])
            results.append(DietPlanHistoryItem(
                id=str(item["_id"]),
                created_at=item["created_at"].isoformat(),
                **plan_data
            ))
        except:
            continue
            
    return results
