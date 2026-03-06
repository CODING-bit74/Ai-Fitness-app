from pydantic import BaseModel
from datetime import datetime
from typing import Optional

class NotificationBase(BaseModel):
    title: str
    message: str
    type: str
    icon_name: Optional[str] = "notifications"
    color_hex: Optional[str] = "#00F2FF"

class NotificationCreate(NotificationBase):
    user_id: str

class NotificationUpdate(BaseModel):
    is_unread: bool

class NotificationResponse(NotificationBase):
    id: str
    is_unread: bool
    created_at: datetime

    class Config:
        from_attributes = True
