from fastapi import APIRouter, Depends, HTTPException
from app.database.session import get_db
from app.models.mongodb_models import UserDB, ChatHistoryDB # We'll use a separate collection for support or flag it
from app.models.mongodb_models import ChatHistoryDB as SupportChatDB # Reuse the schema but target a different collection
from app.routes.deps import get_current_active_user
from motor.motor_asyncio import AsyncIOMotorDatabase
from app.agents.support_agent import SupportAgent
from app.schemas.agent import ChatRequest, AgentResponse, ChatHistoryResponse, ChatMessage
from typing import List

router = APIRouter(prefix="/support", tags=["support"])

@router.post("/chat", response_model=AgentResponse)
async def support_chat(
    request: ChatRequest,
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    agent = SupportAgent(db, current_user)
    
    # Note: NO credit deduction for support chat
    reply = await agent.process_chat(request.message)
    
    # Save both messages to a dedicated support_chat_history collection
    user_msg = {
        "user_id": str(current_user.id),
        "role": "user",
        "content": request.message,
        "created_at": None # Model will handle or we set manually if needed
    }
    ai_msg = {
        "user_id": str(current_user.id),
        "role": "ai",
        "content": reply,
        "created_at": None
    }
    
    # Using raw dicts for insertion to match the pattern in agent.py but redirecting collection
    from datetime import datetime
    now = datetime.utcnow()
    user_msg["created_at"] = now
    ai_msg["created_at"] = now
    
    await db.support_chat_history.insert_many([user_msg, ai_msg])
    
    return AgentResponse(reply=reply)

@router.get("/history", response_model=ChatHistoryResponse)
async def get_support_history(
    current_user: UserDB = Depends(get_current_active_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
):
    cursor = db.support_chat_history.find({"user_id": str(current_user.id)}).sort("created_at", 1)
    history = await cursor.to_list(length=100)
    
    messages = [
        ChatMessage(
            role=msg["role"],
            content=msg["content"],
            created_at=msg["created_at"]
        ) for msg in history
    ]
    
    return ChatHistoryResponse(messages=messages)
