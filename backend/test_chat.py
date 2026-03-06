import asyncio
from app.agents.fitness_agent import FitnessAgent
from app.database.session import get_db
from app.models.mongodb_models import UserDB
from motor.motor_asyncio import AsyncIOMotorClient
from app.core.config import settings

async def test_chat():
    client = AsyncIOMotorClient(settings.DATABASE_URL)
    db = client[settings.MONGO_DB]
    # Creating a mock user
    user = UserDB(email="test@example.com", name="Test User", hashed_password="pwd")
    
    agent = FitnessAgent(db, user)
    reply = await agent.process_chat("")
    print("Agent reply to empty string:", reply)

asyncio.run(test_chat())
