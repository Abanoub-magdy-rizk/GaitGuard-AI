# GaitGuard Module 6

## Hardware pins
- MPU6050 SDA: GPIO21
- MPU6050 SCL: GPIO22
- Buzzer: GPIO15
- Vibration motor 1: GPIO26
- Vibration motor 2: GPIO27

## ESP32 changes
- MPU uses address `0x68`.
- Automatic calibration on startup. Keep the sensor still for the first 3 seconds.
- Low-pass filter and dead-zone reduce sensor noise.
- Live BLE format:
  `IMU:accX,accY,accZ,gyroX,gyroY,gyroZ`
- Commands:
  - `TEST_MOTOR1`
  - `TEST_MOTOR2`
  - `TEST_BUZZER`
  - `TEST_ALL`
  - `STOP_ALL`
  - `START_SESSION`
  - `STOP_SESSION`
  - `READ_SENSOR`
  - `SET_MOTOR:0-255`
  - `SET_BUZZER:300-5000`
  - `ALERT_PRE_FOG`
  - `ALERT_FOG`

## CNN model
The uploaded model is included as:
- `assets/models/fog_cnn_focal.keras`
- `server/trained_models/fog_cnn_focal.keras`

The server endpoint `/predict-cnn` expects a `128 x 3` window:
`accX, accY, accZ`.

## Training / retraining
1. Collect a session from Live Walking Monitor.
2. Press “I had FOG” when freezing happens.
3. Upload Dataset.
4. Server saves CSV in `server/datasets`.
5. Call `/train-cnn` to create a training request.

For full real fine-tuning, install server requirements:
```powershell
cd server
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```
