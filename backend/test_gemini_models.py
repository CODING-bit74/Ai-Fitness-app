import requests

API_KEY = "AIzaSyCiclyH_Kp1-AfhXQH9k-8hpaiC1PwRbgc"
url = f"https://generativelanguage.googleapis.com/v1beta/models?key={API_KEY}"

print("Fetching models...")
response = requests.get(url)

if response.status_code == 200:
    models = response.json().get('models', [])
    for model in models:
        # Check if the model has generateContent capabilities
        if 'generateContent' in model.get('supportedGenerationMethods', []):
            print(f"- {model['name']} (Method: generateContent)")
else:
    print(f"Error {response.status_code}: {response.text}")
