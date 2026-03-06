import asyncio
import httpx
import wave
import struct
import math
from app.core.config import settings

def create_valid_wav(filename):
    sample_rate = 16000
    duration = 1.0
    frequency = 440.0
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        for i in range(int(sample_rate * duration)):
            value = int(32767.0 * math.cos(2 * math.pi * frequency * i / sample_rate))
            data = struct.pack('<h', value)
            wav_file.writeframesraw(data)

async def test_stt():
    create_valid_wav("valid_test.wav")
    SARVAM_BASE_URL = "https://api.sarvam.ai"
    
    with open("valid_test.wav", "rb") as f:
        audio_bytes = f.read()

    async with httpx.AsyncClient(timeout=60.0) as client:
        print("Testing valid wav on /speech-to-text-translate")
        response = await client.post(
            f"{SARVAM_BASE_URL}/speech-to-text-translate",
            headers={
                "api-subscription-key": settings.SARVAM_API_KEY
            },
            files={
                "file": ("valid_test.wav", audio_bytes, "audio/wav")
            }
        )
        print("Endpoint: /speech-to-text-translate")
        print("Status Code 2:", response.status_code)
        print("Response 2:", response.text)

asyncio.run(test_stt())
