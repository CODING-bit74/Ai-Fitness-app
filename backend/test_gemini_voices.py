import asyncio
from app.core.config import settings
from google import genai
from google.genai import types

async def generate_voice(voice_name, filename):
    client = genai.Client(api_key=settings.GEMINI_API_KEY)
    
    # We use a strong, coach-like prompt to see how the different voices handle it
    prompt = "Alright, team! Let's get this workout started. Give me ten burpees, right now! Let's go, let's go, let's go!"
    print(f"Generating {voice_name}...")
    
    result = client.models.generate_content(
        model='gemini-2.5-flash-preview-tts',
        contents=prompt,
        config=types.GenerateContentConfig(
            response_modalities=["AUDIO"],
            speech_config=types.SpeechConfig(
                voice_config=types.VoiceConfig(
                    prebuilt_voice_config=types.PrebuiltVoiceConfig(
                        voice_name=voice_name,
                    )
                )
            )
        ),
    )

    if result.candidates and result.candidates[0].content.parts:
        for part in result.candidates[0].content.parts:
            if part.inline_data and part.inline_data.mime_type.startswith('audio/'):
                with open(filename, "wb") as f:
                    f.write(part.inline_data.data)
                print(f"Saved {filename}")

async def main():
    # The known Gemini TTS voices
    voices = ["Puck", "Charon", "Kore", "Aoede", "Fenrir"]
    for voice in voices:
        await generate_voice(voice, f"gemini_voice_{voice.lower()}.wav")

asyncio.run(main())
