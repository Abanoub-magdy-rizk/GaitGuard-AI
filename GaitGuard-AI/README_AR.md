# GaitGuard AI - شرح عربي سريع

مشروع GaitGuard عبارة عن نظام كامل لمتابعة حركة المشي واكتشاف Freezing of Gait باستخدام:

- تطبيق Flutter.
- ESP32 + MPU6050.
- Buzzer + 2 Vibration Motors.
- FastAPI Server.
- CNN Prediction.
- Dataset Collection.
- Incremental Retraining.
- Firebase للدخول والشات والدكتور.

## تشغيل السيرفر

```powershell
cd server
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

افتح:

```text
http://127.0.0.1:8000/docs
```

## تشغيل التطبيق

```powershell
cd flutter_app
flutter clean
flutter pub get
flutter run
```

في Settings حط Server URL مثلًا:

```text
http://192.168.1.6:8000
```

## رفع كود ESP32

افتح الملف:

```text
esp32/ESP32_GaitGuard_Final/ESP32_GaitGuard_Final.ino
```

الإعدادات:

```text
Board: ESP32 Dev Module أو DOIT ESP32 DEVKIT V1
Upload Speed: 115200
Serial Monitor: 115200
```

## التوصيلات

| القطعة | Pin |
|---|---:|
| SDA MPU6050 | GPIO21 |
| SCL MPU6050 | GPIO22 |
| Buzzer | GPIO15 |
| Motor 1 | GPIO26 |
| Motor 2 | GPIO27 |

## خطوات الريترين

1. Start Session من التطبيق.
2. التطبيق يجمع IMU Data.
3. Upload Dataset للسيرفر.
4. الدكتور يعمل Approval.
5. السيرفر يعمل تدريب Incremental.
6. يظهر Evaluation.
7. لو الموديل الجديد أفضل، يتم اعتماده.
8. لو وحش، نعمل Rollback.
