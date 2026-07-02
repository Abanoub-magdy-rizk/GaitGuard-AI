# Firebase Setup

This folder contains Firebase example configuration files.

## Configure Your Own Firebase Project

From `flutter_app`:

```powershell
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure
```

Select:

```text
Android
Web (optional)
```

Expected output:

```text
flutter_app/lib/firebase_options.dart
flutter_app/android/app/google-services.json
```

## Firebase Features Used

- Authentication.
- Firestore chat.
- Doctor/patient records.
- Data approvals.

## Important

Do not commit private service account keys or `.env` files.
