# GaitGuard ESP32 Wiring

Final pins used by the Flutter app and ESP32 firmware:

- MPU6050 SDA -> GPIO21
- MPU6050 SCL -> GPIO22
- Buzzer -> GPIO15
- Vibration Motor 1 -> GPIO26
- Vibration Motor 2 -> GPIO27
- Common GND is required.

Bluetooth name: `ESP32_FOG`

Commands expected from Flutter:

- `TEST_MOTOR1`
- `TEST_MOTOR2`
- `TEST_BUZZER`
- `TEST_ALL`
- `STOP_ALL`
- `START_SESSION`
- `STOP_SESSION`
- `READ_SENSOR`

Live data format sent to Flutter:

`IMU:accX,accY,accZ,gyroX,gyroY,gyroZ`
