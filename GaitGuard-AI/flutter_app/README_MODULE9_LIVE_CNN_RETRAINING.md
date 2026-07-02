# GaitGuard Module 9 - Live CNN + Retraining + Stable Hardware

## What changed

### ESP32 firmware
Path:
`hardware/ESP32_GaitGuard_Final/ESP32_GaitGuard_Final.ino`

- Uses the register-based MPU6050 reader that worked with your hardware.
- MPU6050 on `0x68`, `SDA=21`, `SCL=22`.
- Buzzer on `GPIO15`.
- Vibration motors on `GPIO26` and `GPIO27`.
- Sends live data in the app format:
  - `IMU:ax,ay,az,gx,gy,gz`
  - `M:value`
  - `FREEZE:0/1`
  - `BAT:NOT_CONNECTED` if no battery divider is installed.
- Accepts the Flutter commands:
  - `TEST_MOTOR1`
  - `TEST_MOTOR2`
  - `TEST_BUZZER`
  - `TEST_ALL`
  - `START_LIVE`
  - `STOP_LIVE`
  - `READ_SENSOR`
  - `SET_MOTOR:0-255`
  - `SET_BUZZER:0-255`
  - `ALERT_PRE_FOG`
  - `ALERT_FOG`
  - `STOP_ALL`

### FastAPI server
Path:
`server/main.py`

- Added `/predict-cnn-live`.
- Keeps `/predict-cnn`.
- Keeps incremental retraining:
  - `/train-cnn-incremental`
  - `/training-evaluation`
  - `/ai-data-advice`
  - `/doctor/pending-training-data`
  - `/doctor/approve-training-data`
  - `/model-versions`
  - `/rollback-model`

### Flutter
- Live monitor already collects 128 samples and sends them to the CNN server.
- Server API includes `predictCnnLive`.
- Bluetooth parser supports `IMU`, `M`, `FREEZE`, and `BAT`.

## Run server

```powershell
cd server
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

## Run Flutter

```powershell
flutter clean
flutter pub get
flutter run
```

## Important

Battery will show `NOT_CONNECTED` unless you add a voltage divider to `GPIO35` and set:

```cpp
#define USE_BATTERY_ADC true
```
