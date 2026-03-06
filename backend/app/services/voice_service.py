from fastapi import UploadFile
import httpx
from app.core.config import settings
from openai import AsyncOpenAI
from app.core.config import settings
from fastapi import UploadFile
import httpx
import base64
import wave
import io

SARVAM_BASE_URL = "https://api.sarvam.ai"

async def text_to_speech(text: str, voice_id: str = "echo") -> bytes:
    """
    Calls OpenAI TTS model to generate a response with a specific voice.
    """
    if not settings.OPENAI_API_KEY:
        return b"mock_audio_data_replace_with_openai"

    client = AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
    
    response = await client.audio.speech.create(
        model="tts-1",
        voice=voice_id,
        input=text
    )
    
    return response.read()


async def speech_to_text(audio_file: UploadFile) -> str:
    """
    Calls Sarvam AI saaras:v3 STT model.
    """
    if not settings.SARVAM_API_KEY:
        return "This is a mock transcription from user audio."

    audio_bytes = await audio_file.read()
    
    async with httpx.AsyncClient(timeout=60.0) as client:
        print(f"File received: {audio_file.filename}, Type: {audio_file.content_type}, Size: {len(audio_bytes)} bytes")
        response = await client.post(
            f"{SARVAM_BASE_URL}/speech-to-text-translate",
            headers={
                "api-subscription-key": settings.SARVAM_API_KEY
            },
            files={
                "file": (audio_file.filename, audio_bytes, audio_file.content_type)
            },
            data={
                "model": "saaras:v3"
            }
        )
        
        # Write to log file for debugging
        with open("sarvam_log.txt", "a") as logf:
            logf.write(f"--- STT Request ---\n")
            logf.write(f"Size: {len(audio_bytes)}, Type: {audio_file.content_type}\n")
            logf.write(f"Status: {response.status_code}\n")
            logf.write(f"Response: {response.text}\n")
            
        if response.status_code == 200:
            data = response.json()
            text = data.get("transcript", data.get("text", "")).strip()
            print(f"Sarvam STT returned text: '{text}'")
            return text
        print(f"Sarvam STT failed: {response.status_code} {response.text}")
        raise Exception(f"Sarvam AI STT failed: {response.text}")
