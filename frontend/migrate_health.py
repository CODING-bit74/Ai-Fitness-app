import os

files = [
    'lib/services/health_service.dart',
    'lib/screens/connected_devices_screen.dart'
]

for f in files:
    with open(f, 'r') as file:
        content = file.read()
    
    # In health ^13.3.1, HealthDataPoint is used.
    # We just need to fix `NumericHealthValue` cast and the `Health` class instantiation.
    # The errors say: Undefined class 'Health'. 
    # Let me check if the class is actually called HealthFactory in ^13.3.1 or if it's just 'Health'.
    content = content.replace("Health()", "Health()")
        
    with open(f, 'w') as file:
        file.write(content)
