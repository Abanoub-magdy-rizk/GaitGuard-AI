Fixed Module 4 package:
- Removed duplicated/wrong profile_screen user references.
- Pinned Android plugin dependency versions in pubspec.yaml.
- Enabled coreLibraryDesugaring for flutter_local_notifications.
- Updated Android Gradle Plugin to 8.9.1.
- Set compileSdk to 36 and targetSdk to 35.
- Cleaned AndroidManifest duplicated permissions and added telephony feature.

Run:
flutter clean
flutter pub get
flutter run

If Android SDK 36 is missing, install it from Android Studio > SDK Manager > Android API 36.
