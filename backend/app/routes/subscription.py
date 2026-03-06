from fastapi import APIRouter, Depends, HTTPException
from app.database.session import get_db
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.routes.deps import get_current_active_user
from app.models.mongodb_models import UserDB
from pydantic import BaseModel

router = APIRouter(prefix="/subscription", tags=["subscription"])

class PurchaseRequest(BaseModel):
    plan_id: str

@router.get("/credits", response_model=dict)
async def get_credits(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    # get_current_active_user handles daily credit resets
    plan = getattr(current_user, "current_plan", "free_15")
    return {"ai_credits": current_user.ai_credits, "current_plan": plan}

@router.post("/purchase", response_model=dict)
async def purchase_credits(
    request: PurchaseRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """
    Simulates a purchase and adds credits to the user.
    """
    plan_id = request.plan_id
    credits_to_add = 0
    
    if plan_id == "free_15":
        credits_to_add = 15
    elif plan_id == "pro_250":
        credits_to_add = 250
    elif plan_id == "elite_yearly":
        credits_to_add = 3000
    else:
        raise HTTPException(status_code=400, detail="Invalid plan ID")
        
    # Get current credits to safely increment
    user = await db.users.find_one({"_id": current_user.id})
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
        
    current_credits = user.get("ai_credits", 0)
    new_credits = current_credits + credits_to_add
    
    await db.users.update_one(
        {"_id": current_user.id},
        {"$set": {"ai_credits": new_credits, "current_plan": plan_id}}
    )
    
    return {"message": "Purchase successful", "ai_credits": new_credits, "current_plan": plan_id}
