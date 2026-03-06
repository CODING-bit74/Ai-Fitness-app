import asyncio
from openai import AsyncOpenAI
from app.core.config import settings

async def test_voices():
    client = AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
    text = "नमस्ते! मैं आपका नया फिटनेस कोच हूँ। कृपया मुझे बताएं कि मैं आपकी कैसे मदद कर सकता हूँ?"
    
    voices = ["echo", "onyx", "fable"]
    
    for v in voices:
        print(f"Testing {v}...")
        response = await client.audio.speech.create(
            model="tts-1",
            voice=v,
            input=text
        )
        with open(f"test_voice_{v}.mp3", "wb") as f:
            f.write(response.read())
        print(f"Saved test_voice_{v}.mp3")

asyncio.run(test_voices())
