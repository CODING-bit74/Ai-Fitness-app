import asyncio
from app.services.voice_service import text_to_speech
from app.core.config import settings

async def test_tts():
    text1 = "Aapko apna protein intake badhana chahiye to build muscle."
    text3 = "आपको अपना प्रोटीन इनटेक बढ़ाना चाहिए to build muscle."
    
    bytes3 = await text_to_speech(text3)
    with open("test_voice_hindi3_devanagari.mp3", "wb") as f:
        f.write(bytes3)
        
    print("Voice saved to test_voice_hindi3_devanagari.mp3")

asyncio.run(test_tts())
