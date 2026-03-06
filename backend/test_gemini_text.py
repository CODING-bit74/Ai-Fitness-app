import requests
API_KEY = "AIzaSyCiclyH_Kp1-AfhXQH9k-8hpaiC1PwRbgc"
url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={API_KEY}"
payload = {"contents": [{"parts": [{"text": "Say hello."}]}]}
print("Running text generation...")
resp = requests.post(url, json=payload, headers={'Content-Type': 'application/json'})
print(resp.status_code)
print(resp.json())
