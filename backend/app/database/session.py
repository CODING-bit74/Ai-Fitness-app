from motor.motor_asyncio import AsyncIOMotorClient
from app.core.config import settings

class Database:
    client: AsyncIOMotorClient = None

db = Database()

async def get_db():
    if db.client is None:
        db.client = AsyncIOMotorClient(settings.DATABASE_URL)
    yield db.client[settings.MONGO_DB]

async def close_db_connection():
    if db.client is not None:
        db.client.close()
