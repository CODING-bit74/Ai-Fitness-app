from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import settings

app = FastAPI(
    title=settings.PROJECT_NAME,
    version="1.0.0",
    description="Backend for AI Fitness App with Agentic RAG, Voice & Vision AI"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

from fastapi.staticfiles import StaticFiles
import os

# Ensure static directory exists
os.makedirs("static/avatars", exist_ok=True)
app.mount("/static", StaticFiles(directory="static"), name="static")

from app.routes.auth import router as auth_router
from app.routes.agent import router as agent_router
from app.routes.voice import router as voice_router
from app.routes.vision import router as vision_router
from app.routes.progress import router as progress_router
from app.routes.activity import router as activity_router
from app.routes.websocket import router as websocket_router
from app.routes.workouts import router as workouts_router
from app.routes.body_scan import router as body_scan_router
from app.routes.food_scan import router as food_scan_router
from app.routes.diet import router as diet_router
from app.routes.history import router as history_router
from app.routes.subscription import router as subscription_router
from app.routes.support import router as support_router
from app.routes.notifications import router as notifications_router

app.include_router(auth_router)
app.include_router(agent_router)
app.include_router(voice_router)
app.include_router(vision_router)
app.include_router(progress_router)
app.include_router(activity_router)
app.include_router(websocket_router)
app.include_router(workouts_router)
app.include_router(body_scan_router)
app.include_router(food_scan_router)
app.include_router(diet_router)
app.include_router(history_router)
app.include_router(subscription_router)
app.include_router(support_router)
app.include_router(notifications_router)

@app.get("/")
def read_root():
    return {"message": "Welcome to AI Fitness App Backend"}
