from pydantic_settings import BaseSettings
from typing import Optional

class Settings(BaseSettings):
    PROJECT_NAME: str = "AI Fitness App"
    SECRET_KEY: str = "super_secret_temporary_key_for_jwt_auth"  # Should be changed in production
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7 days

    # Database
    MONGO_USER: str = ""
    MONGO_PASSWORD: str = ""
    MONGO_SERVER: str = "localhost"
    MONGO_PORT: str = "27017"
    MONGO_DB: str = "aifitness"

    @property
    def DATABASE_URL(self) -> str:
        if self.MONGO_USER and self.MONGO_PASSWORD:
            return f"mongodb://{self.MONGO_USER}:{self.MONGO_PASSWORD}@{self.MONGO_SERVER}:{self.MONGO_PORT}"
        # Local unauthenticated default for testing
        return f"mongodb://{self.MONGO_SERVER}:{self.MONGO_PORT}"

    # AI Integration
    OPENAI_API_KEY: Optional[str] = None
    SARVAM_API_KEY: Optional[str] = None
    GEMINI_API_KEY: Optional[str] = None

    class Config:
        env_file = ".env"

settings = Settings()
