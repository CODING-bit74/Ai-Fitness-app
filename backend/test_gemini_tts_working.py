import os
from google import genai
from google.genai import types

# Use the key the user provided in the chat
API_KEY = "AIzaSyCiclyH_Kp1-AfhXQH9k-8hpaiC1PwRbgc"

client = genai.Client(api_key=API_KEY)

print("Executing request with google-genai using correct model...")
try:
    result = client.models.generate_content(
        model='gemini-2.5-flash-preview-tts', # Correct model name for TTS
        contents='Get ready for your workout! We are going to start with 10 jumping jacks.',
        config=types.GenerateContentConfig(
            response_modalities=["AUDIO"],
            speech_config=types.SpeechConfig(
                voice_config=types.VoiceConfig(
                    prebuilt_voice_config=types.PrebuiltVoiceConfig(
                        voice_name="Puck",
                    )
                )
            )
        ),
    )

    if result.candidates and result.candidates[0].content.parts:
        for part in result.candidates[0].content.parts:
            if part.inline_data and part.inline_data.mime_type.startswith('audio/'):
                with open("gemini_test_audio_success.wav", "wb") as f:
                    f.write(part.inline_data.data)
                print("Successfully generated and saved gemini_test_audio_success.wav!")
                break
        else:
            print("No audio data found in response.")
    else:
        print("No candidates or parts in response.")
except Exception as e:
    print(f"Error: {e}")
