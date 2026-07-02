# ESP32 Firmware

This folder contains the firmware for the GaitGuard wearable device.

## Main File

```text
ESP32_GaitGuard_Final/ESP32_GaitGuard_Final.ino
```

## Hardware Pins

| Component | ESP32 Pin |
|---|---:|
| MPU6050 SDA | GPIO21 |
| MPU6050 SCL | GPIO22 |
| Buzzer | GPIO15 |
| Vibration Motor 1 | GPIO26 |
| Vibration Motor 2 | GPIO27 |
| Battery ADC optional | GPIO35 |

## Upload Steps

1. Open Arduino IDE.
2. Open `ESP32_GaitGuard_Final.ino`.
3. Select board:

```text
ESP32 Dev Module
```

or:

```text
DOIT ESP32 DEVKIT V1
```

4. Select the correct COM port.
5. Upload.
6. Open Serial Monitor at `115200` baud.

## Bluetooth Name

```text
ESP32_FOG
```

## Data Sent to App

```text
IMU:ax,ay,az,gx,gy,gz
M:motion_value
FREEZE:0/1
BAT:NOT_CONNECTED
```

## Commands Received from App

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

## Testing MPU6050

If MPU readings do not appear, use an I2C scanner and confirm:

```text
Device found at 0x68
```

## Battery Note

Battery percentage needs a voltage divider connected to GPIO35. If no voltage divider is connected, keep:

```cpp
#define USE_BATTERY_ADC false
```
