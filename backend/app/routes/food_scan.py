from fastapi import APIRouter, Depends, HTTPException, UploadFile, File
from app.routes.deps import get_current_active_user
from app.database.session import get_db
from app.models.mongodb_models import FoodScanDB, UserDB
from app.schemas.food_scan import (
    FoodScanResult,
    FoodScanResponse,
    FoodSearchRequest,
    FoodSearchResponse,
    ManualFoodEntryRequest,
    ManualFoodEntryResponse
)
from motor.motor_asyncio import AsyncIOMotorDatabase
import asyncio
import os
import shutil
import base64
from app.services.openai_service import analyze_food_image_with_vision
from datetime import datetime

router = APIRouter(prefix="/food-scan", tags=["Food Scan"])

async def _upsert_daily_nutrition(db: AsyncIOMotorDatabase, user_id: str, calories: int, protein: float, carbs: float, fats: float):
    """
    Finds or creates today's DailyActivityDB record for the user and increments
    their consumed macros based on the scanned/logged food.
    """
    today_str = datetime.utcnow().strftime("%Y-%m-%d")
    
    # Upsert: Increment macros if document exists for today, else create it with zeros then increment
    await db.daily_activity.update_one(
        {"user_id": user_id, "date": today_str},
        {
            "$inc": {
                "calories_consumed": calories,
                "protein_g": protein,
                "carbs_g": carbs,
                "fats_g": fats
            },
            "$setOnInsert": {
                "steps": 0,
                "calories_burned": 0,
                "heart_rate": 0,
                "created_at": datetime.utcnow()
            }
        },
        upsert=True
    )

@router.post("/analyze", response_model=FoodScanResponse)
async def analyze_food_image(
    file: UploadFile = File(...),
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """
    Accepts an uploaded image of food, simulates an AI CV analysis,
    saves the nutritional data to standard MongoDB, and returns it.
    """
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})

    try:
        # 1. Save the file temporarily
        temp_dir = "temp_uploads"
        os.makedirs(temp_dir, exist_ok=True)
        file_path = os.path.join(temp_dir, file.filename)
        
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        # 2. Read file and encode to Base64
        with open(file_path, "rb") as image_file:
            base64_image = base64.b64encode(image_file.read()).decode("utf-8")

        # 3. Request True AI Vision Analysis from GPT-4o
        vision_result = await analyze_food_image_with_vision(base64_image)

        # 4. Parse JSON Response into Schema
        simulated_data = FoodScanResult(
            food_name=vision_result.get("food_name", "Unknown Food"),
            calories=int(vision_result.get("calories", 0)),
            protein_g=float(vision_result.get("protein_g", 0.0)),
            carbs_g=float(vision_result.get("carbs_g", 0.0)),
            fats_g=float(vision_result.get("fats_g", 0.0))
        )

        # 5. Save Telemetry to MongoDB
        food_scan_db = FoodScanDB(
            user_id=str(current_user.id),
            food_name=simulated_data.food_name,
            calories=simulated_data.calories,
            protein_g=simulated_data.protein_g,
            carbs_g=simulated_data.carbs_g,
            fats_g=simulated_data.fats_g
        )
        await db.food_scans.insert_one(food_scan_db.model_dump(by_alias=True, exclude={"id"}))

        # 6. Increment Daily Dietary Stats for the User
        await _upsert_daily_nutrition(
            db=db,
            user_id=str(current_user.id),
            calories=simulated_data.calories,
            protein=simulated_data.protein_g,
            carbs=simulated_data.carbs_g,
            fats=simulated_data.fats_g
        )

        # 7. Clean up the temp file
        if os.path.exists(file_path):
            os.remove(file_path)

        # 8. Return Data
        return FoodScanResponse(
            success=True,
            data=simulated_data,
            message="Food analyzed successfully."
        )

    except Exception as e:
        # Cleanup on failure
        if 'file_path' in locals() and os.path.exists(file_path):
             os.remove(file_path)
             
        raise HTTPException(
            status_code=500,
            detail=f"Failed to analyze food: {str(e)}"
        )

@router.post("/search", response_model=FoodSearchResponse)
async def search_food(
    request: FoodSearchRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """
    Takes a string query (e.g., '100g chicken breast') and asks GPT to
    generate 3-5 realistic nutritional breakdown matches.
    """
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})

    try:
        from app.services.openai_service import search_food_nutrition
        results_data = await search_food_nutrition(request.query)
        
        parsed_results = []
        for item in results_data:
            parsed_results.append(FoodScanResult(
                food_name=item.get("food_name", "Unknown Food"),
                calories=int(item.get("calories", 0)),
                protein_g=float(item.get("protein_g", 0.0)),
                carbs_g=float(item.get("carbs_g", 0.0)),
                fats_g=float(item.get("fats_g", 0.0))
            ))
            
        return FoodSearchResponse(
            success=True,
            results=parsed_results,
            message=f"Found {len(parsed_results)} results for '{request.query}'."
        )

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Failed to search food: {str(e)}"
        )

@router.post("/manual", response_model=ManualFoodEntryResponse)
async def log_manual_food(
    request: ManualFoodEntryRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    """
    Manually saves a searched/selected food item directly to MongoDB.
    """
    try:
        food_scan_db = FoodScanDB(
            user_id=str(current_user.id),
            food_name=request.food_name,
            calories=request.calories,
            protein_g=request.protein_g,
            carbs_g=request.carbs_g,
            fats_g=request.fats_g
        )
        await db.food_scans.insert_one(food_scan_db.model_dump(by_alias=True, exclude={"id"}))

        # Increment Daily Dietary Stats for the User
        await _upsert_daily_nutrition(
            db=db,
            user_id=str(current_user.id),
            calories=request.calories,
            protein=request.protein_g,
            carbs=request.carbs_g,
            fats=request.fats_g
        )

        result_data = FoodScanResult(
            food_name=food_scan_db.food_name,
            calories=food_scan_db.calories,
            protein_g=food_scan_db.protein_g,
            carbs_g=food_scan_db.carbs_g,
            fats_g=food_scan_db.fats_g
        )

        return ManualFoodEntryResponse(
            success=True,
            data=result_data,
            message="Food logged manually successfully.",
            created_at=food_scan_db.created_at
        )

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Failed to log manual food: {str(e)}"
        )
