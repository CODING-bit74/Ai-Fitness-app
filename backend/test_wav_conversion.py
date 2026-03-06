import wave
import io
import asyncio
from app.services.voice_service import text_to_speech
from app.core.config import settings

async def test_wav():
    print("Generating audio...")
    raw_pcm_bytes = await text_to_speech("This is a test of the WAV container formatting.")
    
    if not raw_pcm_bytes:
        print("Failed to get audio")
        return

    print(f"Got {len(raw_pcm_bytes)} bytes of PCM data.")
    
    # Create WAV container in memory
    wav_io = io.BytesIO()
    with wave.open(wav_io, 'wb') as wav_file:
        wav_file.setnchannels(1)      # Mono
        wav_file.setsampwidth(2)      # 16-bit (2 bytes)
        wav_file.setframerate(24000)  # 24kHz is standard for Gemini TTS
        wav_file.writeframes(raw_pcm_bytes)
        
    wav_bytes = wav_io.getvalue()
    
    with open("gemini_proper_container.wav", "wb") as f:
        f.write(wav_bytes)
        
    print(f"Saved proper WAV file ({len(wav_bytes)} bytes)")
    
    # Read headers to verify
    with open("gemini_proper_container.wav", "rb") as f:
        header = f.read(44)
        print(f"Header: {header[:16].hex()}")
        if header.startswith(b'RIFF'):
            print("Valid RIFF header confirmed.")

asyncio.run(test_wav())
