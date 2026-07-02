# Datasets

This folder stores sample CSV datasets used for AI training and testing.

## Expected Columns

Recommended CSV columns:

```text
patient_id,session_id,timestamp,accX,accY,accZ,gyroX,gyroY,gyroZ,prediction,probability,label,event_id
```

## Labels

Accepted label values:

```text
Walking
Pre-FOG
FOG
```

## Dataset Collection Flow

1. Patient starts a walking session in the Flutter app.
2. ESP32 sends live IMU readings.
3. App stores readings locally.
4. Patient/doctor labels FOG events.
5. App uploads CSV to FastAPI server.
6. Doctor approves dataset.
7. Server uses it for incremental retraining.
