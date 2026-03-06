import json
from datetime import datetime
from app.services.openai_service import generate_tool_completion
from app.models.mongodb_models import UserDB
from motor.motor_asyncio import AsyncIOMotorDatabase

class SupportAgent:
    def __init__(self, db: AsyncIOMotorDatabase, user: UserDB):
        self.db = db
        self.user = user

    async def process_chat(self, user_message: str) -> str:
        system_prompt = (
            "You are the AI support representative for the AI Fitness App. "
            "Your goal is to help users with technical issues, app features, and account questions. "
            "You are friendly, professional, and concise.\n\n"
            "ABOUT THE APP:\n"
            "- It provides AI-powered workout and diet planning.\n"
            "- Users have AI Credits to generate plans. Each plan costs 1 credit.\n"
            "- Subscriptions (Pro/Elite) provide monthly credits and advanced features.\n"
            "- Bluetooth connectivity allows syncing with smartwatches and fitness bands.\n"
            "- Google Fit and Fitbit sync via Health Connect (Android) or Apple Health (iOS).\n\n"
            "RULES:\n"
            "1. Be helpful and empathetic.\n"
            "2. If you don't know the answer, ask the user to email Support@starappai.com.\n"
            "3. Do NOT provide fitness or medical advice; refer those to the 'AI Coach'.\n"
            "4. Keep responses brief (1-3 sentences)."
        )

        messages = [
            {"role": "system", "content": system_prompt}
        ]
        
        # Fetch last 10 support messages for context
        cursor = self.db.support_chat_history.find({"user_id": str(self.user.id)}).sort("created_at", -1).limit(10)
        history = await cursor.to_list(length=10)
        
        for msg in reversed(history):
            role_to_use = "assistant" if msg["role"] == "ai" else msg["role"]
            messages.append({"role": role_to_use, "content": msg["content"]})
            
        messages.append({"role": "user", "content": user_message})
        
        # Support agent doesn't need complex tools for now, just text completion
        from app.services.openai_service import generate_completion
        full_prompt = "\n".join([f"{m['role']}: {m['content']}" for m in messages])
        response = await generate_completion(full_prompt, system_prompt=system_prompt)
        
        return response.strip()
