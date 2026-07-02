# System Architecture

```text
MPU6050 Sensor
     ↓ I2C
ESP32 Firmware
     ↓ Bluetooth Serial
Flutter Mobile App
     ↓ HTTP
FastAPI AI Server
     ↓
CNN Prediction + Incremental Retraining
     ↓
Doctor Approval + Model Versioning
```

## Components

### ESP32

Reads sensor data, controls buzzer and motors, and sends IMU data over Bluetooth.

### Flutter App

Displays live monitoring, charts, AI status, patient profile, doctor dashboard, emergency tools, and settings.

### FastAPI Server

Receives datasets, handles prediction, training reports, model versioning, and rollback.

### Firebase

Authentication, chat, and cloud records.

### AI/CNN

Uses windows of 128 sensor samples to predict Walking, Pre-FOG, or FOG.
