import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_notification_service.dart';
import 'app_settings_service.dart';

class EmergencyResult {
  final bool locationOk;
  final bool smsOpened;
  final bool callOpened;
  final String message;

  const EmergencyResult({
    required this.locationOk,
    required this.smsOpened,
    required this.callOpened,
    required this.message,
  });
}

class EmergencyService {
  EmergencyService._();
  static final EmergencyService instance = EmergencyService._();

  Future<Position?> _getPosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      return null;
    }
  }

  Future<EmergencyResult> sendSos({required String patientName}) async {
    final contacts = AppSettingsService.instance.emergencyContacts.value;
    final firstPhone = contacts.isEmpty ? '123' : contacts.first.phone;

    final position = await _getPosition();
    final mapLink = position == null
        ? 'Location unavailable'
        : 'https://maps.google.com/?q=${position.latitude},${position.longitude}';

    final message =
        'GaitGuard SOS: $patientName may need help now. Location: $mapLink';

    bool smsOpened = false;
    bool callOpened = false;

    final smsUri = Uri.parse('sms:$firstPhone?body=${Uri.encodeComponent(message)}');
    if (await canLaunchUrl(smsUri)) {
      smsOpened = await launchUrl(smsUri, mode: LaunchMode.externalApplication);
    }

    final telUri = Uri.parse('tel:$firstPhone');
    if (await canLaunchUrl(telUri)) {
      callOpened = await launchUrl(telUri, mode: LaunchMode.externalApplication);
    }

    await AppNotificationService.instance.showEmergencyNotification(
      title: 'GaitGuard SOS',
      body: message,
    );

    return EmergencyResult(
      locationOk: position != null,
      smsOpened: smsOpened,
      callOpened: callOpened,
      message: message,
    );
  }
}
