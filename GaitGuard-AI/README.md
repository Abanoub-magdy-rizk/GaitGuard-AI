# GaitGuard AI

GaitGuard AI is a smart wearable + mobile + AI system for monitoring gait, detecting Freezing of Gait (FOG), collecting patient sensor data, and supporting CNN-based prediction and incremental retraining.

> Medical disclaimer: this project is for research, education, and graduation/demo purposes. It is not a certified medical device and must not replace clinical diagnosis or emergency medical care.

## Main Features

- Flutter mobile app for patient/doctor usage.
- ESP32 firmware for MPU6050, vibration motors, buzzer, and Bluetooth communication.
- FastAPI backend for dataset upload, CNN prediction, incremental retraining, evaluation, model versioning, and rollback.
- CNN model assets and training files.
- Firebase-ready authentication/chat/dashboard integration.
- Dataset collection from live IMU readings.
- Doctor approval before training.
- Incremental dataset mixing: old approved data + new patient data.
- Evaluation report after training.

## Repository Structure

```text
GaitGuard-AI/
├── flutter_app/          # Flutter mobile app
├── esp32/                # ESP32 firmware and hardware notes
├── server/               # FastAPI backend server
├── ai/                   # CNN model, notebooks, training/model files
├── datasets/             # Sample dataset files
├── firebase/             # Firebase configuration examples
├── docs/                 # Architecture, API, dataset, training docs
├── paper/                # Research papers / project documents
├── README.md             # Main project guide
├── .gitignore
└── LICENSE
```

## Quick Start

### 1. Run the FastAPI Server

```powershell
cd server
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

Open:

```text
http://127.0.0.1:8000/docs
```

For mobile testing on the same Wi-Fi, use your PC IP address, for example:

```text
http://192.168.1.6:8000
```

### 2. Run the Flutter App

```powershell
cd flutter_app
flutter clean
flutter pub get
flutter run
```

Inside the app settings, set the server URL to your PC IP:

```text
http://YOUR_PC_IP:8000
```

### 3. Upload ESP32 Firmware

Open:

```text
esp32/ESP32_GaitGuard_Final/ESP32_GaitGuard_Final.ino
```

Use Arduino IDE:

```text
Board: ESP32 Dev Module / DOIT ESP32 DEVKIT V1
Upload Speed: 115200
Flash Mode: DIO
Serial Monitor: 115200 baud
```

Bluetooth name:

```text
ESP32_FOG
```

## Hardware Pins

| Component | ESP32 Pin |
|---|---:|
| MPU6050 SDA | GPIO 21 |
| MPU6050 SCL | GPIO 22 |
| Buzzer | GPIO 15 |
| Vibration Motor 1 | GPIO 26 |
| Vibration Motor 2 | GPIO 27 |
| Battery ADC optional | GPIO 35 |

## Bluetooth Protocol

ESP32 sends:

```text
IMU:ax,ay,az,gx,gy,gz
M:motion_value
FREEZE:0/1
BAT:NOT_CONNECTED or BAT:percentage
```

Flutter sends:

```text
TEST_MOTOR1
TEST_MOTOR2
TEST_BUZZER
TEST_ALL
START_LIVE
STOP_LIVE
READ_SENSOR
SET_MOTOR:200
SET_BUZZER:200
ALERT_PRE_FOG
ALERT_FOG
STOP_ALL
```

## CNN Live Prediction Flow

```text
MPU6050 → ESP32 → Bluetooth → Flutter 128-sample window → FastAPI /predict-cnn-live → Prediction → Hardware alert
```

Classes:

```text
Walking
Pre-FOG
FOG
```

## Retraining Flow

```text
Patient session data → Upload CSV → Doctor approval → Incremental training → Evaluation → Model version → Rollback if needed
```

Default training mix:

```text
70% old approved data + 30% new patient data
```

Relevant endpoints:

```text
POST /upload-dataset
GET  /doctor/pending-training-data
POST /doctor/approve-training-data
POST /train-cnn-incremental
GET  /training-evaluation
GET  /model-versions
POST /rollback-model
```

## Firebase Setup

Firebase files are included as examples in `firebase/`.
For your own Firebase project, run:

```powershell
cd flutter_app
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure
```

Then verify:

```text
lib/firebase_options.dart
android/app/google-services.json
```

## GitHub Upload Steps

```powershell
git init
git add .
git commit -m "Initial GaitGuard AI release"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/GaitGuard-AI.git
git push -u origin main
```

## Notes

- Battery percentage is only accurate if you connect a voltage divider to GPIO35 and enable `USE_BATTERY_ADC` in the ESP32 firmware.
- The server includes fallback prediction/evaluation logic for demos. Real TensorFlow fine-tuning can be expanded inside `server/main.py` in `_train_or_simulate()`.
- Do not commit private keys, keystores, or `.env` files.
