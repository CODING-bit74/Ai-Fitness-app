import asyncio
from app.services.voice_service import text_to_speech
from app.core.config import settings

async def test_tts():
    text = "Hello! I am your new fitness coach. Let's push some limits today."
    audio_bytes = await text_to_speech(text)
    
    with open("test_voice.mp3", "wb") as f:
        f.write(audio_bytes)
        
    print("Voice saved to test_voice.mp3")

asyncio.run(test_tts())
