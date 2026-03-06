from fastapi import APIRouter, Depends, HTTPException
import json
from app.database.session import get_db
from app.models.mongodb_models import UserDB, ChatHistoryDB, WorkoutDB, DietPlanDB
from app.routes.deps import get_current_active_user
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.agents.fitness_agent import FitnessAgent
from app.schemas.agent import ChatRequest, PlanRequest, AgentResponse, ChatHistoryResponse, ChatMessage
from typing import List

router = APIRouter(prefix="/agent", tags=["agent"])

@router.post("/workout-plan", response_model=AgentResponse)
async def generate_workout_plan(
    request: PlanRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    agent = FitnessAgent(db, current_user)
    
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})
    
    reply = await agent.generate_workout_plan(request.goals, request.current_status)
    
    # Fetch the newly saved workout
    workout_raw = await db.workouts.find_one(
        {"user_id": str(current_user.id)},
        sort=[("created_at", -1)]
    )
    
    workout_data = None
    if workout_raw:
        workout_data = WorkoutDB.model_validate(workout_raw).model_dump(by_alias=True)
    
    return AgentResponse(reply=reply, workout=workout_data)

@router.post("/diet-plan", response_model=AgentResponse)
async def generate_diet_plan(
    request: PlanRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    agent = FitnessAgent(db, current_user)
    
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})
    
    reply = await agent.generate_diet_plan(request.goals, request.current_status)
    
    # Fetch the newly saved diet plan
    diet_raw = await db.diet_plans.find_one(
        {"user_id": str(current_user.id)},
        sort=[("created_at", -1)]
    )
    
    diet_data = None
    if diet_raw:
        diet_data = DietPlanDB.model_validate(diet_raw).model_dump(by_alias=True)
    
    return AgentResponse(reply=reply, diet=diet_data)

@router.post("/custom-plan")
async def generate_custom_plan(
    request: ChatRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """Generates a professional-grade combined workout and diet plan based on user request."""
    agent = FitnessAgent(db, current_user)
    
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})
    
    plan = await agent.generate_heavy_duty_plan(request.message)
    
    # Save the plans to the database if they were generated successfully
    if "workout" in plan:
        workout_data = plan["workout"]
        workout = WorkoutDB(
            user_id=str(current_user.id),
            title=workout_data.get("workout_name", "Elite Custom Workout"),
            description="Auto-generated Elite Plan",
            exercises=json.dumps(workout_data.get("exercises", []))
        )
        workout_dict = workout.model_dump(by_alias=True, exclude={"id"})
        workout_dict["plan_tag"] = "custom_elite"
        await db.workouts.insert_one(workout_dict)
        plan["workout_id"] = str(workout.id)

    if "diet" in plan:
        diet_data = plan["diet"]
        diet = DietPlanDB(
            user_id=str(current_user.id),
            title=diet_data.get("plan_name", "Elite Custom Diet"),
            meals=json.dumps(diet_data.get("meals", []))
        )
        diet_dict = diet.model_dump(by_alias=True, exclude={"id"})
        diet_dict["plan_tag"] = "custom_elite"
        await db.diet_plans.insert_one(diet_dict)
        plan["diet_id"] = str(diet.id)

    return plan

@router.post("/chat", response_model=AgentResponse)
async def agent_chat(
    request: ChatRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    # Process with agent FIRST
    agent = FitnessAgent(db, current_user)
    
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})
    
    reply = await agent.process_chat(request.message)
    
    # Save both messages to MongoDB
    user_msg = ChatHistoryDB(user_id=str(current_user.id), role="user", content=request.message)
    ai_msg = ChatHistoryDB(user_id=str(current_user.id), role="ai", content=reply)
    
    await db.chat_history.insert_many([
        user_msg.model_dump(by_alias=True, exclude={"id"}),
        ai_msg.model_dump(by_alias=True, exclude={"id"})
    ])
    
    return AgentResponse(reply=reply)

@router.get("/history", response_model=ChatHistoryResponse)
async def get_chat_history(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    cursor = db.chat_history.find({"user_id": str(current_user.id)}).sort("created_at", 1)
    history = await cursor.to_list(length=100)
    
    messages = [
        ChatMessage(
            role=msg["role"],
            content=msg["content"],
            created_at=msg["created_at"]
        ) for msg in history
    ]
    
    return ChatHistoryResponse(messages=messages)
