from fastapi import APIRouter, Depends, HTTPException
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.database.session import get_db
from app.models.mongodb_models import UserDB
from app.routes.deps import get_current_active_user
from app.schemas.workout import WorkoutScreenResponse
from app.schemas.workout_session import WorkoutPlanResponse, WorkoutCompletionRequest
from app.agents.fitness_agent import FitnessAgent
from datetime import datetime
import json

router = APIRouter(prefix="/workouts", tags=["workouts"])

@router.get("/screen", response_model=WorkoutScreenResponse)
async def get_workout_screen_data(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    # 1. Fetch Latest Workout for Featured Card
    workout = await db.workouts.find_one(
        {"user_id": str(current_user.id)},
        sort=[("created_at", -1)]
    )
    
    # Defaults based on Goal
    workout_titles = {
        "Lose Weight": "Fat Burning HIIT",
        "Build Muscle": "Heavy Strength: Chest & Back",
        "Stay Fit": "Functional Mobility Flow"
    }
    
    default_workout_title = workout_titles.get(current_user.primary_goal, "Full Body Workout")
    
    today = datetime.utcnow().strftime("%Y-%m-%d")
    activity = await db.daily_activity.find_one({
        "user_id": str(current_user.id),
        "date": today
    })
    is_completed = activity.get("workout_completed", False) if activity else False

    # Calculate progress or load realistic defaults
    featured_workout = {
        "title": workout["title"] if workout else default_workout_title,
        "duration": "45 mins",
        "calories": 450,
        "level": current_user.level or "Intermediate",
        "image_url": "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&q=80&w=1000",
        "progress": 1.0 if is_completed else 0.0
    }

    # 2. Get AI Recommendation
    agent = FitnessAgent(db, current_user)
    try:
        recommendation = await agent.get_daily_recommendation()
        rec_text = recommendation.get("text", "Based on your recent performance, we recommend a HIIT session today to boost your metabolism.")
    except Exception:
        rec_text = f"Stay consistent with your {current_user.primary_goal or 'fitness'} goals today! You're doing great."

    # 3. Recent History
    # Fetch latest activity logs
    history_cursor = db.daily_activity.find(
        {"user_id": str(current_user.id)}
    ).sort("date", -1).limit(3)
    
    history_logs = await history_cursor.to_list(length=3)
    
    recent_history = []
    if history_logs:
        for log in history_logs:
            # Parse date for UI
            try:
                dt = datetime.strptime(log["date"], "%Y-%m-%d")
                date_str = dt.strftime("%b %d")
            except:
                date_str = log["date"]
                
            recent_history.append({
                "title": f"Daily Activity", # Could map this to specific workout types if saved
                "kcal": f"{log.get('calories_burned', 0)} kcal",
                "duration": f"{log.get('active_minutes', 30)} min",
                "date": date_str,
                "raw_date": log["date"]
            })
    else:
        # Fallback if no history
        recent_history = [
            {"title": "Upper Body Power", "kcal": "340 kcal", "duration": "45 min", "date": "Yesterday"},
            {"title": "Morning HIIT Run", "kcal": "215 kcal", "duration": "28 min", "date": "2 days ago"}
        ]

    # 4. Exercise Library Stats (Dynamic)
    # Use date to seed variability and react to completion
    import random
    seed = int(datetime.utcnow().strftime("%Y%m%d"))
    random.seed(seed)
    
    # Base counts with some random variability (+/- 5%)
    def dynamic_count(base):
        delta = int(base * 0.05)
        return base + random.randint(-delta, delta)

    if is_completed:
        # User finished their tasks, show "Daily Goal Met" or similar for tomorrow
        library_stats = [
            {"title": "Ready for Tomorrow", "count": "Keep it up!", "icon": "bolt", "color": "orange"},
            {"title": "Cardio Rec", "count": "38+ variations", "icon": "favorite", "color": "redAccent"},
            {"title": "Power Moves", "count": f"{dynamic_count(142)} exercises", "icon": "fitness_center", "color": "blue"},
            {"title": "Recovery", "count": "24 sets", "icon": "self_improvement", "color": "green"},
        ]
    else:
        # Standard daily view with dynamic counts
        library_stats = [
            {"title": "Strength", "count": f"{dynamic_count(142)} exercises", "icon": "fitness_center", "color": "blue"},
            {"title": "Cardio", "count": f"{dynamic_count(38)} exercises", "icon": "favorite", "color": "redAccent"},
            {"title": "HIIT", "count": f"{dynamic_count(56)} exercises", "icon": "bolt", "color": "orange"},
            {"title": "Mobility", "count": f"{dynamic_count(24)} exercises", "icon": "self_improvement", "color": "green"},
        ]

    return WorkoutScreenResponse(
        featured_workout=featured_workout,
        recommendation=rec_text,
        recent_history=recent_history,
        library_stats=library_stats
    )

@router.get("/generate", response_model=WorkoutPlanResponse)
async def generate_daily_workout(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """Generates a dynamic daily workout tailored to the user's profile."""
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})
    
    agent = FitnessAgent(db, current_user)
    workout_plan = await agent.generate_dynamic_workout()
    return WorkoutPlanResponse(**workout_plan)

@router.post("/complete")
async def complete_workout(
    data: WorkoutCompletionRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """Saves the completed workout metrics to DailyActivityDB."""
    today = datetime.utcnow().strftime("%Y-%m-%d")
    
    # 1. Check if this is the first workout today to award credits
    activity = await db.daily_activity.find_one({
        "user_id": str(current_user.id),
        "date": today
    })
    
    first_completion_today = False
    if not activity or not activity.get("workout_completed", False):
        first_completion_today = True
    
    credits_earned = 2 if first_completion_today else 0
    
    # 2. Upsert daily activity
    await db.daily_activity.update_one(
        {"user_id": str(current_user.id), "date": today},
        {
            "$inc": {
                "calories_burned": data.calories_burned,
                "duration_minutes": data.duration_minutes,
                "exercises_done": data.exercises_done
            },
            "$set": {
                "workout_completed": True,
                "exercises": [ex.model_dump() for ex in data.exercises]
            }
        },
        upsert=True
    )
    
    # 3. Update User (XP and Credits)
    xp_award = 50 + (data.duration_minutes // 2)
    
    update_ops = {"$inc": {"xp": xp_award}}
    if credits_earned > 0:
        update_ops["$inc"]["ai_credits"] = credits_earned
        
    await db.users.update_one(
        {"_id": current_user.id},
        update_ops
    )
    
    # Fetch updated user for level calculation
    updated_user = await db.users.find_one({"_id": current_user.id})
    
    # Calculate and update level (Every 1000 XP = 1 Level)
    new_xp = updated_user.get("xp", 0)
    new_level = (new_xp // 1000) + 1
    
    if new_level != updated_user.get("level", 1):
        await db.users.update_one(
            {"_id": current_user.id},
            {"$set": {"level": new_level}}
        )

    msg = f"Workout completed! You earned {xp_award} XP."
    if credits_earned > 0:
        msg += f" Plus {credits_earned} AI credits today! 🚀"

    return {
        "status": "success", 
        "message": msg, 
        "xp_earned": xp_award,
        "credits_earned": credits_earned
    }

@router.get("/exercises/{category}")
async def get_exercises_by_category(
    category: str,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """Returns a list of exercises for a specific category."""
    # In a real app, this would query an exercises collection. 
    # For now, we'll return a comprehensive static list based on the category.
    
    exercise_data = {
        "Strength": [
            {"name": "Bench Press", "difficulty": "Intermediate", "description": "Chest, Shoulders, Triceps"},
            {"name": "Squats", "difficulty": "Beginner", "description": "Quads, Glutes, Hamstrings"},
            {"name": "Deadlift", "difficulty": "Advanced", "description": "Back, Legs, Core"},
            {"name": "Overhead Press", "difficulty": "Intermediate", "description": "Shoulders, Triceps"},
            {"name": "Barbell Rows", "difficulty": "Intermediate", "description": "Back, Biceps"},
            {"name": "Pull-ups", "difficulty": "Intermediate", "description": "Back, Biceps"},
            {"name": "Dips", "difficulty": "Intermediate", "description": "Triceps, Chest"},
            {"name": "Lunges", "difficulty": "Beginner", "description": "Legs, Glutes"}
        ],
        "Cardio": [
            {"name": "Running", "difficulty": "Beginner", "description": "Full Body, Cardiovascular"},
            {"name": "Cycling", "difficulty": "Beginner", "description": "Legs, Cardiovascular"},
            {"name": "Swimming", "difficulty": "Intermediate", "description": "Full Body, Cardiovascular"},
            {"name": "Jump Rope", "difficulty": "Beginner", "description": "Full Body, Cardiovascular"},
            {"name": "Rowing", "difficulty": "Intermediate", "description": "Full Body, Cardiovascular"},
            {"name": "Stair Climber", "difficulty": "Intermediate", "description": "Legs, Cardiovascular"}
        ],
        "HIIT": [
            {"name": "Burpees", "difficulty": "Intermediate", "description": "Full Body, Explosive"},
            {"name": "Mountain Climbers", "difficulty": "Beginner", "description": "Core, Cardiovascular"},
            {"name": "Jumping Jacks", "difficulty": "Beginner", "description": "Full Body, Cardiovascular"},
            {"name": "Box Jumps", "difficulty": "Advanced", "description": "Legs, Explosive"},
            {"name": "Battle Ropes", "difficulty": "Advanced", "description": "Arms, Core, Cardiovascular"},
            {"name": "Sprints", "difficulty": "Advanced", "description": "Legs, Cardiovascular"}
        ],
        "Mobility": [
            {"name": "Cat-Cow Stretch", "difficulty": "Beginner", "description": "Spine, Core"},
            {"name": "Downward Dog", "difficulty": "Beginner", "description": "Full Body, Flexibility"},
            {"name": "Pigeon Pose", "difficulty": "Intermediate", "description": "Hips, Flexibility"},
            {"name": "Thoracic Rotations", "difficulty": "Beginner", "description": "Upper Back, Spine"},
            {"name": "Hip Flexor Stretch", "difficulty": "Beginner", "description": "Hips, Lower Back"},
            {"name": "Shoulder Pass-throughs", "difficulty": "Beginner", "description": "Shoulders, Mobility"}
        ]
    }
    
    return exercise_data.get(category, [])
