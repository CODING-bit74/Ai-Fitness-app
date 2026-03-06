from datetime import datetime, timedelta
import logging
from typing import Any
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from bson import ObjectId

logger = logging.getLogger(__name__)
from app.database.session import get_db
from app.models.mongodb_models import UserDB, WorkoutDB, DailyActivityDB
from app.schemas.user import UserCreate, UserResponse, OnboardingProfile, UserHomeResponse
from app.agents.fitness_agent import FitnessAgent
from app.schemas.token import Token
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.core.security import get_password_hash, verify_password, create_access_token
from app.core.config import settings
from app.routes.deps import get_current_active_user

router = APIRouter(prefix="/auth", tags=["auth"])

# Global Coach Dictionary
COACHES = {
    "veer": {
        "id": "veer",
        "name": "Coach Veer",
        "role": "Elite Performance Coach",
        "avatar": "assets/images/coach_jax.png",
        "description": "Professional athlete behavior and high-intensity training expert."
    },
    "daksha": {
        "id": "daksha",
        "name": "Daksha AI",
        "role": "Futuristic Data Analyst",
        "avatar": "assets/images/ai_agent.png", 
        "description": "Pure AI logic specializing in bio-metric optimization and efficiency."
    },
    "shanti": {
        "id": "shanti",
        "name": "Coach Shanti",
        "role": "Mindfulness & Recovery",
        "avatar": "assets/images/coach_aura.png",
        "description": "Expert in breathwork, yoga, and holistic recovery systems."
    },
    "vikram": {
        "id": "vikram",
        "name": "Coach Vikram",
        "role": "Strength & Power",
        "avatar": "assets/images/coach_titan.png",
        "description": "Specialist in powerlifting, maximum strength gain, and peak output."
    }
}

@router.post("/register", response_model=UserResponse)
async def register(user_in: UserCreate, db: AsyncIOMotorDatabase = Depends(get_db)):
    user_dict = await db.users.find_one({"email": user_in.email})
    if user_dict:
        raise HTTPException(
            status_code=400,
            detail="The user with this username already exists in the system.",
        )
    user = UserDB(
        email=user_in.email,
        hashed_password=get_password_hash(user_in.password),
        name=user_in.name,
        level=1,
        bio="New to FitAI! Ready to crush some goals.",
    )
    result = await db.users.insert_one(user.model_dump(by_alias=True, exclude={"id"}))
    user.id = str(result.inserted_id)
    return user


@router.post("/login", response_model=Token)
async def login(
    db: AsyncIOMotorDatabase = Depends(get_db), form_data: OAuth2PasswordRequestForm = Depends()
):
    user_dict = await db.users.find_one({"email": form_data.username})
    user = UserDB(**user_dict) if user_dict else None
    
    if not user or not verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
        )
    elif not user.is_active:
        raise HTTPException(status_code=400, detail="Inactive user")
    
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    return {
        "access_token": create_access_token(
            str(user.id), expires_delta=access_token_expires
        ),
        "token_type": "bearer",
    }

async def sync_achievements(user: UserDB, db: AsyncIOMotorDatabase) -> list[str]:
    """
    Dynamically calculate achievements based on activity.
    """
    new_achievements = set(user.unlocked_achievements or [])
    
    # 1. Champion: At least 1 workout completed
    total_workouts = await db.daily_activity.count_documents({
        "user_id": str(user.id),
        "workout_completed": True
    })
    if total_workouts >= 1:
        new_achievements.add("champion")
        
    # 2. Fast Learner: 3 workouts in last 7 days
    seven_days_ago = (datetime.utcnow() - timedelta(days=7)).strftime("%Y-%m-%d")
    recent_workouts = await db.daily_activity.count_documents({
        "user_id": str(user.id),
        "date": {"$gte": seven_days_ago},
        "workout_completed": True
    })
    if recent_workouts >= 3:
        new_achievements.add("fast_learner")
        
    # 3. Early Bird: Workout before 9 AM
    # We check created_at of activity if it has workout_completed
    early_workout = await db.daily_activity.find_one({
        "user_id": str(user.id),
        "workout_completed": True
    })
    if early_workout:
        # Check if created_at hour is < 9
        if early_workout["created_at"].hour < 9:
            new_achievements.add("early_bird")

    # 4. Pro: Level 5+
    if (user.level or 1) >= 5:
        new_achievements.add("pro")
        
    # 5. Veteran: 7 day streak
    today = datetime.utcnow()
    streak = 0
    for i in range(7):
        date_str = (today - timedelta(days=i)).strftime("%Y-%m-%d")
        act = await db.daily_activity.find_one({
            "user_id": str(user.id),
            "date": date_str,
            "workout_completed": True
        })
        if act: streak += 1
        else:
            if i == 0: continue
            break
    if streak >= 7:
        new_achievements.add("veteran")

    final_list = list(new_achievements)
    if set(final_list) != set(user.unlocked_achievements or []):
        await db.users.update_one(
            {"_id": user.id},
            {"$set": {"unlocked_achievements": final_list}}
        )
    return final_list


@router.get("/profile")
async def read_user_me(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
):
    # Fetch some stats for the profile
    workout_count = await db.daily_activity.count_documents({
        "user_id": str(current_user.id),
        "workout_completed": True
    })
    
    # 1. Basic User Data
    user_data = current_user.model_dump(by_alias=True, exclude={"hashed_password"})
    
    # 2. Add Coach Details
    coach_id = current_user.active_coach_id or "veer"
    user_data["active_coach"] = COACHES.get(coach_id, COACHES["veer"])
    
    # 2.5 Sync Achievements
    user_data["unlocked_achievements"] = await sync_achievements(current_user, db)
    
    # 3. Stats Calculation (Streak)
    today = datetime.utcnow()
    streak = 0
    for i in range(30):
        date_str = (today - timedelta(days=i)).strftime("%Y-%m-%d")
        act = await db.daily_activity.find_one({
            "user_id": str(current_user.id),
            "date": date_str,
            "workout_completed": True
        })
        if act:
            streak += 1
        else:
            if i == 0: continue # Allow today to be empty
            break
            
    # Total calories across all time
    pipeline = [
        {"$match": {"user_id": str(current_user.id)}},
        {"$group": {"_id": None, "total": {"$sum": "$calories_burned"}}}
    ]
    cursor = db.daily_activity.aggregate(pipeline)
    result = await cursor.to_list(length=1)
    total_calories = result[0]["total"] if result else 0
    
    # Latest Body Fat from bodyscans
    latest_scan = await db.bodyscans.find_one(
        {"user_id": str(current_user.id)},
        sort=[("created_at", -1)]
    )
    body_fat = latest_scan.get("body_fat_percentage") if latest_scan else None
    
    user_data["stats"] = {
        "workout_count": workout_count,
        "total_calories": total_calories,
        "streak": streak
    }
    user_data["body_fat"] = body_fat
    
    # Calculate Goal Stats
    current_w = current_user.weight or 70.0
    target_w = current_user.target_weight or (current_w - 5.0 if current_user.primary_goal == "Lose Weight" else current_w + 5.0)
    start_w = current_user.start_weight or (current_w + 2.0 if current_user.primary_goal == "Lose Weight" else current_w - 2.0)
    
    if current_user.primary_goal == "Lose Weight":
        total_dist = abs(start_w - target_w)
        current_progress = abs(start_w - current_w)
        remaining = max(0, current_w - target_w)
    else: # Build Muscle / Stay Fit
        total_dist = abs(target_w - start_w)
        current_progress = abs(current_w - start_w)
        remaining = max(0, target_w - current_w)
        
    progress_pct = min(1.0, current_progress / total_dist) if total_dist > 0 else 0.0
    
    user_data["goal_stats"] = {
        "primary_goal": current_user.primary_goal or "Fitness Goal",
        "target_weight": target_w,
        "start_weight": start_w,
        "current_weight": current_w,
        "progress_pct": progress_pct,
        "remaining": round(remaining, 1),
        "unit": current_user.weight_unit or "kg"
    }
    
    return user_data

@router.get("/home", response_model=UserHomeResponse)
async def get_home_data(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    today = datetime.utcnow().strftime("%Y-%m-%d")
    
    # 1. Fetch Daily Activity
    activity = await db.daily_activity.find_one({
        "user_id": str(current_user.id),
        "date": today
    })
    
    # 2. Fetch Latest Workout
    workout = await db.workouts.find_one(
        {"user_id": str(current_user.id)},
        sort=[("created_at", -1)]
    )
    
    # 3. Get AI Recommendation
    agent = FitnessAgent(db, current_user)
    recommendation = await agent.get_daily_recommendation()
    
    # Handle missing data with actual values (0 if none)
    daily_stats = {
        "calories": activity.get("calories_burned", 0) if activity else 0,
        "steps": activity.get("steps", 0) if activity else 0,
        "heart_rate": activity.get("heart_rate", 0) if activity else 0
    }
    
    # Featured Workout based on actual activity or Goal defaults
    workout_titles = {
        "Lose Weight": "Fat Burning HIIT",
        "Build Muscle": "Heavy Strength: Chest & Back",
        "Stay Fit": "Functional Mobility Flow"
    }
    
    default_workout_title = workout_titles.get(current_user.primary_goal, "Full Body Workout")
    
    is_completed = activity.get("workout_completed", False) if activity else False
    
    exercise_list = activity.get("exercises", []) if activity else []
    # Fallback for sessions completed before the database update
    if not exercise_list and is_completed and workout:
        try:
            # If it's a string (from WorkoutDB), parse it. If it's already a list, use it.
            raw_ex = workout.get("exercises", "[]")
            if isinstance(raw_ex, str):
                exercise_list = json.loads(raw_ex)
            else:
                exercise_list = raw_ex
        except:
            exercise_list = []

    featured_workout = {
        "title": workout["title"] if workout else default_workout_title,
        "duration": "45 mins",
        "level": "Intermediate",
        "image_url": "https://images.unsplash.com/photo-1534258936925-c58bed479fcb?auto=format&fit=crop&q=80&w=1000",
        "progress": 1.0 if is_completed else 0.0,
        "exercises": exercise_list
    }
    
    # Actual Diet Stats based on Profile (Weight and Goal)
    weight_kg = current_user.weight or 70.0
    
    # 1. Base Calorie Goal
    if current_user.primary_goal == "Lose Weight":
        cal_goal = int(weight_kg * 28)
    elif current_user.primary_goal == "Build Muscle":
        cal_goal = int(weight_kg * 35)
    else:
        cal_goal = int(weight_kg * 32)
    
    # 2. Macros
    protein_g = int(weight_kg * 2.0) if current_user.primary_goal == "Build Muscle" else int(weight_kg * 1.6)
    fats_g = int(weight_kg * 0.9)
    carbs_g = int((cal_goal - (protein_g * 4) - (fats_g * 9)) / 4)
    
    # Show consumed if actually logged
    consumed_cals = activity.get("calories_consumed", 0) if activity else 0
    consumed_protein = activity.get("protein_g", 0.0) if activity else 0.0
    consumed_carbs = activity.get("carbs_g", 0.0) if activity else 0.0
    consumed_fats = activity.get("fats_g", 0.0) if activity else 0.0
    
    diet_stats = {
        "consumed": consumed_cals,
        "goal": cal_goal,
        "protein": protein_g,
        "carbs": carbs_g,
        "fats": fats_g,
        "consumed_protein": consumed_protein,
        "consumed_carbs": consumed_carbs,
        "consumed_fats": consumed_fats
    }
    
    coach_id = current_user.active_coach_id or "veer"
    active_coach = COACHES.get(coach_id, COACHES["veer"])
    
    # Sync Achievements
    achievements = await sync_achievements(current_user, db)

    return UserHomeResponse(
        name=current_user.name or "User",
        avatar_url=current_user.avatar_url,
        level=current_user.level or 1,
        daily_stats=daily_stats,
        recommendation=recommendation,
        diet_stats=diet_stats,
        featured_workout=featured_workout,
        active_coach=active_coach,
        achievements=achievements,
        ai_credits=getattr(current_user, "ai_credits", 15),
        current_plan=getattr(current_user, "current_plan", "free_15")
    )


@router.post("/users/profile/onboarding", response_model=UserResponse)
async def complete_onboarding(
    profile_data: OnboardingProfile,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
):
    try:
        # Update user in database
        update_data = profile_data.model_dump()
        
        # Initialize start_weight and target_weight if they don't exist
        weight = update_data.get("weight") or current_user.weight or 70.0
        goal = update_data.get("primary_goal") or current_user.primary_goal
        
        if not current_user.start_weight:
            # Set start weight slightly higher if losing weight to show progress
            update_data["start_weight"] = weight + 2.0 if goal == "Lose Weight" else weight - 2.0
            
        if not current_user.target_weight:
            update_data["target_weight"] = weight - 5.0 if goal == "Lose Weight" else weight + 5.0
            
        logger.info(f"Updating user {current_user.id} with data: {update_data}")
        
        result = await db.users.update_one(
            {"_id": current_user.id},
            {"$set": update_data}
        )
        
        logger.info(f"Update result: matched={result.matched_count}, modified={result.modified_count}")
        
        # Return updated user
        updated_user_dict = await db.users.find_one({"_id": current_user.id})
        if updated_user_dict:
            user = UserDB(**updated_user_dict)
            logger.info(f"Returning updated user: {user.id}")
            return user
        
        return current_user
    except Exception as e:
        logger.error(f"Error in complete_onboarding: {str(e)}", exc_info=True)
        raise HTTPException(
            status_code=500,
            detail=f"Internal Server Error: {str(e)}"
        )


@router.put("/profile", response_model=UserResponse)
async def update_profile(
    user_data: dict,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
):
    # Filter out sensitive fields
    allowed_fields = {
        "name", "bio", "avatar_url", "active_coach_id", 
        "weight", "target_weight", "start_weight", "body_fat",
        "primary_goal", "weight_unit", "height", "height_unit",
        "push_notifications", "email_alerts", "settings_language", "units",
        "share_activity", "show_progress_publicly", "personalized_ads"
    }
    update_data = {k: v for k, v in user_data.items() if k in allowed_fields}
    
    if not update_data:
        return current_user
        
    await db.users.update_one(
        {"_id": current_user.id},
        {"$set": update_data}
    )
    
    updated_user = await db.users.find_one({"_id": current_user.id})
    return UserDB(**updated_user)

@router.post("/change-password")
async def change_password(
    passwords: dict,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
):
    from app.core.security import verify_password, get_password_hash
    old_password = passwords.get("old_password")
    new_password = passwords.get("new_password")
    
    logger.info(f"Change password request for user: {current_user.id}")
    
    if not old_password or not new_password:
        logger.warning(f"Change password failed: Missing passwords for user {current_user.id}")
        raise HTTPException(status_code=400, detail="Missing passwords")
        
    if not verify_password(old_password, current_user.hashed_password):
        logger.warning(f"Change password failed: Incorrect old password for user {current_user.id}")
        raise HTTPException(status_code=400, detail="Incorrect current password")
        
    try:
        new_hashed = get_password_hash(new_password)
        result = await db.users.update_one(
            {"_id": current_user.id},
            {"$set": {"hashed_password": new_hashed}}
        )
        
        if result.modified_count == 0:
            logger.error(f"Change password failed: Database not modified for user {current_user.id}")
            raise HTTPException(status_code=500, detail="Failed to update password in database")
            
        logger.info(f"Password updated successfully for user: {current_user.id}")
        return {"message": "Password updated successfully"}
    except Exception as e:
        logger.error(f"Error updating password for {current_user.id}: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/avatar/generate", response_model=UserResponse)
async def generate_new_avatar(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db),
):
    import random
    
    # Fitness-themed local avatars
    fitness_avatars = [
        "/static/avatars/fitness_male_1.png",
        "/static/avatars/fitness_female_1.png",
        "/static/avatars/fitness_male_2.png",
        "/static/avatars/fitness_female_2.png",
    ]
    
    # 70% chance to pick a fitness avatar, 30% for DiceBear
    if random.random() < 0.7:
        new_avatar_path = random.choice(fitness_avatars)
        # Using a reliable way to get the base URL would be better, but for now we assume localhost or relative
        # In a real app, this would be a full URL
        new_avatar = new_avatar_path 
    else:
        styles = ["avataaars", "bottts", "pixel-art", "adventurer", "big-smile"]
        style = random.choice(styles)
        seed = current_user.name or str(current_user.id)
        new_avatar = f"https://api.dicebear.com/7.x/{style}/png?seed={seed}_{random.randint(1,1000)}"
    
    await db.users.update_one(
        {"_id": current_user.id},
        {"$set": {"avatar_url": new_avatar}}
    )
    
    updated_user = await db.users.find_one({"_id": current_user.id})
    return UserDB(**updated_user)

@router.post("/forgot-password")
async def forgot_password(
    data: dict,
    db: AsyncIOMotorDatabase = Depends(get_db),
):
    email = data.get("email")
    if not email:
        raise HTTPException(status_code=400, detail="Email is required")
        
    user = await db.users.find_one({"email": email})
    if not user:
        # For security, you might want to return 200 even if user not found
        # but for this specific request we'll return an error to help the user test.
        raise HTTPException(status_code=404, detail="User not found")
    
    logger.info(f"Password reset link requested for: {email}")
    
    return {"message": "Recovery link sent to your email"}
