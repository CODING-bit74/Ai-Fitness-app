from fastapi import APIRouter, Depends, UploadFile, File, Form
from fastapi.responses import Response
from app.models.mongodb_models import UserDB
from app.routes.deps import get_current_active_user
from app.services.voice_service import text_to_speech, speech_to_text

router = APIRouter(prefix="/voice", tags=["voice"])

@router.post("/text-to-speech")
async def generate_tts(
    text: str = Form(...),
    current_user: UserDB = Depends(get_current_active_user)
):
    VOICE_MAP = {
        "veer": "echo",     # Male
        "daksha": "nova",   # Female
        "shanti": "shimmer",# Female/Zen
        "vikram": "onyx"    # Male/Strong
    }
    
    coach_id = current_user.active_coach_id or "veer"
    voice_id = VOICE_MAP.get(coach_id, "echo")
    
    audio_content = await text_to_speech(text, voice_id=voice_id)
    return Response(content=audio_content, media_type="audio/mpeg")

@router.post("/speech-to-text")
async def process_stt(
    audio: UploadFile = File(...),
    current_user: UserDB = Depends(get_current_active_user)
):
    transcription = await speech_to_text(audio)
    return {"text": transcription}
