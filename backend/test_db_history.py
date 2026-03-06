import asyncio
from app.database.session import get_db
from motor.motor_asyncio import AsyncIOMotorClient
from app.core.config import settings

async def check_history():
    client = AsyncIOMotorClient(settings.DATABASE_URL)
    db = client[settings.MONGO_DB]
    
    cursor = db.chat_history.find({}).sort("created_at", -1).limit(10)
    history = await cursor.to_list(length=10)
    
    for msg in reversed(history):
        print(f"[{msg.get('role', 'unknown').upper()}] {msg.get('content')}")

if __name__ == "__main__":
    asyncio.run(check_history())
