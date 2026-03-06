import requests
import base64
import json
import os
import sys

# Get API key from .env
with open('/Users/arpitmishra/ai_fitness/backend/.env', 'r') as f:
    env_content = f.read()
    
gemini_key = None
for line in env_content.split('\n'):
    if line.startswith('OPENAI_API_KEY='):
        # The user's new key might be here? Let's check the current key
        pass
        
    if line.startswith('GEMINI_API_KEY='):
        gemini_key = line.split('=')[1].strip()

# Use the key the user provided in the chat
API_KEY = "AIzaSyCiclyH_Kp1-AfhXQH9k-8hpaiC1PwRbgc"

# We must use the v1alpha API for TTS voice configuration according to recent documentation
url = f"https://generativelanguage.googleapis.com/v1alpha/models/gemini-2.5-flash:generateContent?key={API_KEY}"

payload = {
    "contents": [{
        "parts": [{"text": "Hello! I am the new Gemini AI Text to Speech model. I am ready to be your AI fitness coach!"}]
    }],
    "generationConfig": {
        "responseModalities": ["AUDIO"],
        "speechConfig": {
            "voiceConfig": {
                "prebuiltVoiceConfig": {
                    "voiceName": "Puck"
                }
            }
        }
    }
}

print("Executing request to v1alpha...")
response = requests.post(url, json=payload, headers={'Content-Type': 'application/json'})

if response.status_code == 200:
    data = response.json()
    try:
        parts = data['candidates'][0]['content']['parts']
        for part in parts:
            if 'inlineData' in part and part['inlineData']['mimeType'].startswith('audio/'):
                audio_b64 = part['inlineData']['data']
                audio_bytes = base64.b64decode(audio_b64)
                with open("gemini_test_audio_alpha.wav", "wb") as f:
                    f.write(audio_bytes)
                print("Successfully generated and saved gemini_test_audio_alpha.wav!")
                break
        else:
            print("No audio data found in response.", json.dumps(data, indent=2))
    except (KeyError, IndexError) as e:
        print("Error parsing response:", e)
        print(json.dumps(data, indent=2))
else:
    print(f"Error {response.status_code}: {response.text}")
