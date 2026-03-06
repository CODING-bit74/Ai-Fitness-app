import asyncio
import httpx
from app.core.config import settings

async def test_stt():
    SARVAM_BASE_URL = "https://api.sarvam.ai"
    # Create a dummy payload
    dummy_wav = b"RIFF$" + b"\x00"*40  # mock wav header
    async with httpx.AsyncClient(timeout=60.0) as client:
        print("Testing with Authorization: Bearer")
        response = await client.post(
            f"{SARVAM_BASE_URL}/speech-to-text",
            headers={
                "Authorization": f"Bearer {settings.SARVAM_API_KEY}"
            },
            files={
                "file": ("test.wav", dummy_wav, "audio/wav")
            }
        )
        print("Endpoint: /speech-to-text")
        print("Status Code 1:", response.status_code)
        print("Response 1:", response.text)

        
        print("\nTesting with api-subscription-key on /speech-to-text-translate")
        response2 = await client.post(
            f"{SARVAM_BASE_URL}/speech-to-text-translate",
            headers={
                "api-subscription-key": f"{settings.SARVAM_API_KEY}"
            },
            files={
                "file": ("test.wav", dummy_wav, "audio/wav")
            }
        )
        print("Endpoint: /speech-to-text-translate")
        print("Status Code 2:", response2.status_code)
        print("Response 2:", response2.text)

asyncio.run(test_stt())
