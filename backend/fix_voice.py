with open("app/services/voice_service.py", "r") as f:
    code = f.read()

code = "from fastapi import UploadFile\nimport httpx\nfrom app.core.config import settings\n" + code

with open("app/services/voice_service.py", "w") as f:
    f.write(code)
