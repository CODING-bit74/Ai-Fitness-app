# AI Fitness App Backend

This is the production-ready backend for the AI Fitness App.

## Features fully implemented:
1. **Core & DB**: FastAPI, PostgreSQL, SQLAlchemy, asyncpg. Modular clean architecture.
2. **Authentication**: JWT, bcrypt password hashing. Routes: `/auth/register`, `/auth/login`, `/auth/profile`.
3. **Agentic RAG**:
   - `FAISS` Vector DB integration.
   - Initial fitness knowledge loading in `app/rag/knowledge_loader.py`.
   - `openai_service.py` to handle `gpt-4o-mini` reasoning and `text-embedding-3-small`.
   - `FitnessAgent` with Tools: `search_fitness_knowledge`, `get_user_progress`, `save_workout_plan`, `save_diet_plan`.
   - Endpoints: `/agent/workout-plan`, `/agent/diet-plan`, `/agent/chat`.
4. **Voice AI**: Sarvam AI text-to-speech and speech-to-text integration at `/voice/text-to-speech` and `/voice/speech-to-text`.
5. **Vision AI**: MediaPipe Pose integration to track pushups and squats via video upload at `/vision/exercise-detect`.
6. **Progress APIs**: Track weight and notes at `/progress/save` and `/progress/history`.
7. **WebSocket**: Realtime live updates endpoint at `/ws/fitness`.

## Setup Instructions

### 1. Environment variables
Edit `.env` inside the `backend` folder and add your API keys:
```
OPENAI_API_KEY=your_key_here
SARVAM_API_KEY=your_key_here
```

### 2. Run Database Migrations / Init
Ensure a PostgreSQL server is running locally on port 5432 with the credentials mapped in `.env`.
Initialize the tables:
```bash
source venv/bin/activate
export PYTHONPATH=.
python app/database/init_db.py
python app/rag/knowledge_loader.py
```

### 3. Start the Server
```bash
./run.sh
```
Or manually:
```bash
source venv/bin/activate
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
The interactive API documentation will be available at [http://localhost:8000/docs](http://localhost:8000/docs).
