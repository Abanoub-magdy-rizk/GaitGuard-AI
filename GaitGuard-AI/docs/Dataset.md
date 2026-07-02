# Dataset Guide

## Source

Data comes from MPU6050 sensor readings sent by ESP32 through Bluetooth.

## Live Data Format

```text
IMU:ax,ay,az,gx,gy,gz
```

## CSV Format

Recommended columns:

```text
patient_id,session_id,timestamp,accX,accY,accZ,gyroX,gyroY,gyroZ,prediction,probability,label,event_id
```

## Labels

```text
Walking
Pre-FOG
FOG
```

## Quality Rules

Do not train on sessions if:

- Bluetooth disconnected many times.
- Sensor was not worn correctly.
- Label is missing.
- Readings are mostly zero.
- Patient did not confirm FOG events.

## Minimum Data

For a demo, collect at least:

```text
128 samples per prediction window
```

For useful retraining, collect balanced data across all classes.
