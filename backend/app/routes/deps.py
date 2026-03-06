from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from jose import jwt, JWTError
from motor.motor_asyncio import AsyncIOMotorDatabase
from bson import ObjectId
from app.core.config import settings
from app.database.session import get_db
from app.models.mongodb_models import UserDB
from app.schemas.token import TokenPayload

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")

async def get_current_user(
    db: AsyncIOMotorDatabase = Depends(get_db), token: str = Depends(oauth2_scheme)
) -> UserDB:
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(
            token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM]
        )
        token_data = TokenPayload(**payload)
        user_id = str(token_data.sub)
        if user_id is None:
            raise credentials_exception
    except JWTError:
        raise credentials_exception
        
    user_dict = await db.users.find_one({"_id": ObjectId(user_id)})
    if user_dict is None:
        raise credentials_exception
    return UserDB(**user_dict)

from datetime import datetime

async def get_current_active_user(
    current_user: UserDB = Depends(get_current_user),
    db: AsyncIOMotorDatabase = Depends(get_db)
) -> UserDB:
    if not current_user.is_active:
        raise HTTPException(status_code=400, detail="Inactive user")
        
    # Check for daily free credits reset
    today_str = datetime.utcnow().strftime("%Y-%m-%d")
    last_reset = getattr(current_user, "last_credit_reset_date", None)
    
    if last_reset != today_str:
        # It's a new day! Give them 15 credits if they have less than 15. 
        # (If they bought a pack and have > 15, don't clip it down to 15)
        current_credits = current_user.ai_credits
        new_credits = max(current_credits, 15)
        
        await db.users.update_one(
            {"_id": current_user.id},
            {"$set": {
                "ai_credits": new_credits,
                "last_credit_reset_date": today_str
            }}
        )
        current_user.ai_credits = new_credits
        current_user.last_credit_reset_date = today_str
        
    return current_user
