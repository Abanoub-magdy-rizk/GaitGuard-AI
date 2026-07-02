# Flutter App

This folder contains the mobile application for GaitGuard AI.

## Main Responsibilities

- Patient dashboard.
- Doctor dashboard.
- Live walking monitoring.
- Bluetooth connection with ESP32.
- Hardware test buttons.
- Dataset collection and upload.
- CNN live prediction through FastAPI.
- Profile, SOS, notifications, chat, settings, language, and dark mode.

## Requirements

- Flutter SDK.
- Android Studio or VS Code.
- Android phone with Bluetooth.
- Firebase project if using login/chat features.

## Run

```powershell
flutter clean
flutter pub get
flutter run
```

## Server URL

Set the server URL from app settings:

```text
http://YOUR_PC_IP:8000
```

Example:

```text
http://192.168.1.6:8000
```

## Firebase

If Firebase files are missing or you want to connect your own project:

```powershell
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure
```

Expected files:

```text
lib/firebase_options.dart
android/app/google-services.json
```

## Important Files

| File / Folder | Description |
|---|---|
| `lib/main.dart` | App entry point |
| `lib/screens/` | App screens |
| `lib/services/` | Bluetooth, server, Firebase, dataset, AI services |
| `assets/images/` | UI images and app assets |
| `assets/models/` | AI model files used by the app |
| `pubspec.yaml` | Flutter dependencies |

## Common Commands

```powershell
flutter doctor
flutter clean
flutter pub get
flutter run
flutter build apk --release
```
