from pydantic import BaseModel
from typing import List
from datetime import datetime

class ChatRequest(BaseModel):
    message: str

class PlanRequest(BaseModel):
    goals: str
    current_status: str

class AgentResponse(BaseModel):
    reply: str
    workout: dict = None
    diet: dict = None

class ChatMessage(BaseModel):
    role: str
    content: str
    created_at: datetime

class ChatHistoryResponse(BaseModel):
    messages: List[ChatMessage]
