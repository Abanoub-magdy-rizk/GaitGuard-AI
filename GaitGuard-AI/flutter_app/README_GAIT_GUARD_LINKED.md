# GaitGuard linked build

This build keeps the same uploaded app design and adds:
- Language setting inside Device Settings
- Dark / Light / System setting inside Device Settings
- FastAPI server URL inside Device Settings
- Check Server button
- Upload Dataset button
- BLE hardware link with ESP32_FOG remains in the same design

## Run server
```powershell
cd server
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

Open from phone:
`http://192.168.1.6:8000`

## Run Flutter
```powershell
flutter clean
flutter pub get
flutter run
```

In Device Settings, set Server URL to:
`http://192.168.1.6:8000`

Then press Check Server and Upload Dataset.

Firebase still needs your local `flutterfire configure` because it depends on your Firebase account/project.
