import requests
import base64
import json

API_KEY = "AIzaSyCiclyH_Kp1-AfhXQH9k-8hpaiC1PwRbgc"
url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={API_KEY}"

payload = {
    "contents": [{"parts": [{"text": "Hello! I am the new Gemini AI Text to Speech model. I am ready to be your AI fitness coach!"}]}],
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

print("Executing request...")
response = requests.post(url, json=payload, headers={'Content-Type': 'application/json'})

if response.status_code == 200:
    data = response.json()
    try:
        parts = data['candidates'][0]['content']['parts']
        for part in parts:
            if 'inlineData' in part and part['inlineData']['mimeType'].startswith('audio/'):
                audio_b64 = part['inlineData']['data']
                audio_bytes = base64.b64decode(audio_b64)
                with open("gemini_test_audio.wav", "wb") as f:
                    f.write(audio_bytes)
                print("Successfully generated and saved gemini_test_audio.wav!")
                break
        else:
            print("No audio data found in response.", json.dumps(data, indent=2))
    except (KeyError, IndexError) as e:
        print("Error parsing response:", e)
        print(json.dumps(data, indent=2))
else:
    print(f"Error {response.status_code}: {response.text}")
