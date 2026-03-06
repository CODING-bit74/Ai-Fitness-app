import asyncio
from app.services.voice_service import text_to_speech
from app.core.config import settings

async def test_tts():
    text1 = "Aapko apna protein intake badhana chahiye to build muscle."
    text2 = "Aapko ah-pnah proh-teen in-take bah-dhah-nah chah-hi-yay to build muscle."
    
    bytes1 = await text_to_speech(text1)
    with open("test_voice_hindi1.mp3", "wb") as f:
        f.write(bytes1)
        
    bytes2 = await text_to_speech(text2)
    with open("test_voice_hindi2_phonetic.mp3", "wb") as f:
        f.write(bytes2)
        
    print("Voices saved to test_voice_hindi1.mp3 and test_voice_hindi2_phonetic.mp3")

asyncio.run(test_tts())
