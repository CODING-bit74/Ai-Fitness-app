from fastapi import APIRouter, Depends, HTTPException
from datetime import datetime
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.database.session import get_db
from app.models.mongodb_models import UserDB, NotificationDB
from app.schemas.notification import NotificationResponse, NotificationUpdate
from app.routes.deps import get_current_active_user
from typing import List
from bson import ObjectId

router = APIRouter(prefix="/notifications", tags=["notifications"])

@router.get("/", response_model=List[NotificationResponse])
async def get_notifications(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    notifications = await db.notifications.find(
        {"user_id": str(current_user.id)}
    ).sort("created_at", -1).to_list(length=50)
    
    # SEED: Create initial notifications if first time
    if not notifications:
        seed_data = [
            {
                "user_id": str(current_user.id),
                "title": "Welcome to AURA AI",
                "message": "Your personal AI Fitness system is online. Let's reach your goals together.",
                "type": "insight",
                "icon_name": "psychology",
                "color_hex": "#00F2FF",
                "is_unread": True,
                "created_at": datetime.utcnow()
            },
            {
                "user_id": str(current_user.id),
                "title": "Daily Credit Awarded",
                "message": "You've earned 2 AI Credits for completing your daily workout! Consistency is key.",
                "type": "achievement",
                "icon_name": "emoji_events",
                "color_hex": "#FF8C00",
                "is_unread": True,
                "created_at": datetime.utcnow()
            },
            {
                "user_id": str(current_user.id),
                "title": "New Goal Tracking",
                "message": "We've synchronized your Apple Health data. Steps and Calories are now live.",
                "type": "reminder",
                "icon_name": "alarm",
                "color_hex": "#00E5FF",
                "is_unread": False,
                "created_at": datetime.utcnow()
            }
        ]
        await db.notifications.insert_many(seed_data)
        notifications = await db.notifications.find(
            {"user_id": str(current_user.id)}
        ).sort("created_at", -1).to_list(length=50)
    
    return [
        NotificationResponse(
            id=str(n["_id"]),
            title=n["title"],
            message=n["message"],
            type=n["type"],
            icon_name=n.get("icon_name", "notifications"),
            color_hex=n.get("color_hex", "#00F2FF"),
            is_unread=n.get("is_unread", True),
            created_at=n["created_at"]
        ) for n in notifications
    ]

@router.put("/{notification_id}", response_model=NotificationResponse)
async def update_notification(
    notification_id: str,
    notification_in: NotificationUpdate,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    result = await db.notifications.find_one_and_update(
        {"_id": ObjectId(notification_id), "user_id": str(current_user.id)},
        {"$set": {"is_unread": notification_in.is_unread}},
        return_document=True
    )
    
    if not result:
        raise HTTPException(status_code=404, detail="Notification not found")
        
    return NotificationResponse(
        id=str(result["_id"]),
        title=result["title"],
        message=result["message"],
        type=result["type"],
        icon_name=result.get("icon_name", "notifications"),
        color_hex=result.get("color_hex", "#00F2FF"),
        is_unread=result["is_unread"],
        created_at=result["created_at"]
    )

@router.delete("/{notification_id}")
async def delete_notification(
    notification_id: str,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    result = await db.notifications.delete_one(
        {"_id": ObjectId(notification_id), "user_id": str(current_user.id)}
    )
    
    if result.deleted_count == 0:
        raise HTTPException(status_code=404, detail="Notification not found")
        
    return {"message": "Notification deleted successfully"}

@router.post("/mark-all-read")
async def mark_all_read(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    await db.notifications.update_many(
        {"user_id": str(current_user.id), "is_unread": True},
        {"$set": {"is_unread": False}}
    )
    return {"message": "All notifications marked as read"}
