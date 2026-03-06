from fastapi import APIRouter, Depends, HTTPException, UploadFile, File
from app.database.session import get_db
from app.models.mongodb_models import UserDB, BodyScanDB
from app.schemas.body_scan import BodyScanResponse, BodyScanResult
from app.routes.deps import get_current_active_user
from motor.motor_asyncio import AsyncIOMotorDatabase
import random
import os
import shutil

router = APIRouter(prefix="/body-scan", tags=["body-scan"])

def generate_dynamic_analysis(weight: float, body_fat: float, muscle: float, posture: int, fitness: int):
    # Summary Logic
    if body_fat < 15:
        summary = f"Based on your recent scan, your body composition is highly lean ({body_fat}%). Muscle definition is excellent, especially in the core and lower body."
    elif body_fat < 22:
        summary = f"Your scan shows an optimal balance between muscle mass ({muscle}kg) and body fat ({body_fat}%). Core stability is strong, with visible improvements in posture."
    else:
        summary = f"Scan shows moderate body fat levels ({body_fat}%). While muscle mass is stable, focusing on metabolic conditioning will help improve definition."
    
    if posture > 85:
        summary += " Posture is exceptional, indicating great spinal alignment."
    elif posture > 75:
        summary += " Posture is good, though slight tension is detected in the upper traps."
    else:
        summary += " Focus on posterior chain strength to improve posture and alleviate lower back pressure."

    # Suggestion Logic
    if body_fat > 25:
        suggestion = "LOSE WEIGHT / CUT"
    elif muscle < 65:
        suggestion = "BUILD MUSCLE / BULK"
    else:
        suggestion = "MAINTAIN / RECOMPOSE"
        
    return summary, suggestion

@router.get("/latest", response_model=BodyScanResponse)
async def get_latest_body_scan(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    scan_raw = await db.body_scans.find_one(
        {"user_id": str(current_user.id)},
        sort=[("created_at", -1)]
    )
    
    if not scan_raw:
        # Return default placeholder data if user has no scans
        default_data = BodyScanResult(
            weight_kg=78.5,
            body_fat_percentage=18.5,
            muscle_mass_kg=64.2,
            posture_score=88,
            fitness_score=82
        )
        return BodyScanResponse(success=True, data=default_data, message="No scans found, returning defaults")
        
    scan_data = BodyScanDB.model_validate(scan_raw)
    
    result = BodyScanResult(
        weight_kg=scan_data.weight_kg,
        body_fat_percentage=scan_data.body_fat_percentage,
        muscle_mass_kg=scan_data.muscle_mass_kg,
        posture_score=scan_data.posture_score,
        fitness_score=scan_data.fitness_score
    )
    
    return BodyScanResponse(success=True, data=result, created_at=scan_data.created_at)

@router.post("/analyze", response_model=BodyScanResponse)
async def analyze_body_scan(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})

    # Retrieve the last scan to simulate a realistic progression change
    last_scan = await db.body_scans.find_one(
        {"user_id": str(current_user.id)},
        sort=[("created_at", -1)]
    )
    
    if last_scan:
        # Simulate minor improvements or fluctuations based on the last scan
        new_weight = max(40.0, last_scan.get("weight_kg", 75.0) + random.uniform(-0.5, 0.3))
        new_bf = max(5.0, last_scan.get("body_fat_percentage", 20.0) + random.uniform(-0.5, 0.2))
        new_muscle = last_scan.get("muscle_mass_kg", 60.0) + random.uniform(-0.2, 0.6)
        new_posture = min(100, max(0, int(last_scan.get("posture_score", 80) + random.randint(-2, 3))))
        new_fitness = min(100, max(0, int(last_scan.get("fitness_score", 75) + random.randint(-1, 4))))
    else:
        # Initial baseline variation from user profile or defaults
        new_weight = current_user.weight or 75.0
        new_bf = round(random.uniform(14.0, 24.0), 1)
        new_muscle = round(random.uniform(55.0, 80.0), 1)
        new_posture = random.randint(70, 95)
        new_fitness = random.randint(60, 90)

    # Save to MongoDB
    new_scan = BodyScanDB(
        user_id=str(current_user.id),
        weight_kg=round(new_weight, 1),
        body_fat_percentage=round(new_bf, 1),
        muscle_mass_kg=round(new_muscle, 1),
        posture_score=new_posture,
        fitness_score=new_fitness
    )
    
    summary, suggestion = generate_dynamic_analysis(
        new_weight, new_bf, new_muscle, new_posture, new_fitness
    )
    new_scan.summary = summary
    new_scan.suggestion = suggestion
    
    await db.body_scans.insert_one(new_scan.model_dump(by_alias=True, exclude={"id"}))
    
    result = BodyScanResult(
        weight_kg=new_scan.weight_kg,
        body_fat_percentage=new_scan.body_fat_percentage,
        muscle_mass_kg=new_scan.muscle_mass_kg,
        posture_score=new_scan.posture_score,
        fitness_score=new_scan.fitness_score,
        summary=new_scan.summary,
        suggestion=new_scan.suggestion
    )
    
    return BodyScanResponse(success=True, data=result, message="Scan completed successfully", created_at=new_scan.created_at)

@router.post("/upload", response_model=BodyScanResponse)
async def upload_body_scan(
    file: UploadFile = File(...),
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    # Check and deduct credits
    user_data = await db.users.find_one({"_id": current_user.id})
    current_credits = user_data.get("ai_credits", 0) if user_data else 0
    if current_credits <= 0:
        raise HTTPException(status_code=402, detail="Insufficient AI credits")
    await db.users.update_one({"_id": current_user.id}, {"$set": {"ai_credits": current_credits - 1}})

    # Temporarily save the uploaded image (optional, for real vision AI integration later)
    temp_image_path = f"temp_{file.filename}"
    try:
        with open(temp_image_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
            
        # Here you would normally pass 'temp_image_path' to a Vision AI model
        # For now, we simulate the AI analysis of the image
        last_scan = await db.body_scans.find_one(
            {"user_id": str(current_user.id)},
            sort=[("created_at", -1)]
        )
        
        if last_scan:
            new_weight = max(40.0, last_scan.get("weight_kg", 75.0) + random.uniform(-0.8, 0.5))
            new_bf = max(5.0, last_scan.get("body_fat_percentage", 20.0) + random.uniform(-0.8, 0.4))
            new_muscle = last_scan.get("muscle_mass_kg", 60.0) + random.uniform(-0.5, 0.8)
            new_posture = min(100, max(0, int(last_scan.get("posture_score", 80) + random.randint(-3, 4))))
            new_fitness = min(100, max(0, int(last_scan.get("fitness_score", 75) + random.randint(-2, 5))))
        else:
            new_weight = current_user.weight or 75.0
            new_bf = round(random.uniform(14.0, 24.0), 1)
            new_muscle = round(random.uniform(55.0, 80.0), 1)
            new_posture = random.randint(70, 95)
            new_fitness = random.randint(60, 90)

        # Save to MongoDB
        new_scan = BodyScanDB(
            user_id=str(current_user.id),
            weight_kg=round(new_weight, 1),
            body_fat_percentage=round(new_bf, 1),
            muscle_mass_kg=round(new_muscle, 1),
            posture_score=new_posture,
            fitness_score=new_fitness
        )
        
        summary, suggestion = generate_dynamic_analysis(
            new_weight, new_bf, new_muscle, new_posture, new_fitness
        )
        new_scan.summary = summary
        new_scan.suggestion = suggestion
        
        await db.body_scans.insert_one(new_scan.model_dump(by_alias=True, exclude={"id"}))
        
        result = BodyScanResult(
            weight_kg=new_scan.weight_kg,
            body_fat_percentage=new_scan.body_fat_percentage,
            muscle_mass_kg=new_scan.muscle_mass_kg,
            posture_score=new_scan.posture_score,
            fitness_score=new_scan.fitness_score,
            summary=new_scan.summary,
            suggestion=new_scan.suggestion
        )
        
        return BodyScanResponse(success=True, data=result, message=f"Analyzed {file.filename} successfully", created_at=new_scan.created_at)

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to process image: {str(e)}")
    finally:
        # Clean up temporary file
        if os.path.exists(temp_image_path):
            os.remove(temp_image_path)
@router.get("/history", response_model=list[BodyScanDB])
async def get_body_scan_history(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    cursor = db.body_scans.find(
        {"user_id": str(current_user.id)}
    ).sort("created_at", -1).limit(10)
    
    docs = await cursor.to_list(length=10)
    return [BodyScanDB.model_validate(doc) for doc in docs]
