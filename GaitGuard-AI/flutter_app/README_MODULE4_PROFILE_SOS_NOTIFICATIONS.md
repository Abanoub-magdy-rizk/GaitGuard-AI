# GaitGuard Module 4 update

This version adds:

- Editable patient profile fields.
- Patient photo selection from gallery.
- Medical information fields: diagnosis, stage, blood type, address, medication, emergency notes.
- Emergency contacts stored locally in settings.
- SOS action that opens SMS/call apps with a Google Maps location link.
- Local notification support.
- Automatic local notification when the live monitor detects FOG/high-risk prediction.
- Patient Information page with patient details and treating doctors.
- Uploaded CNN Keras file copied to `assets/models/fog_cnn_focal.keras` for later conversion to TFLite.

Important:
- Android may not allow automatic phone calls without user confirmation due to platform and Play Store policies. The app opens the phone/SMS apps safely.
- For Google Play, add Privacy Policy and request only needed permissions.
- To run after extracting:
  flutter clean
  flutter pub get
  flutter run
