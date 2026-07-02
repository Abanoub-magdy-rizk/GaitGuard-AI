import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, arabic }

enum AlertMode { vibrationOnly, soundOnly, soundAndVibration, off }

enum AppThemeMode { system, light, dark }

extension AlertModeCommand on AlertMode {
  String get command {
    switch (this) {
      case AlertMode.vibrationOnly:
        return 'VIB';
      case AlertMode.soundOnly:
        return 'SOUND';
      case AlertMode.soundAndVibration:
        return 'BOTH';
      case AlertMode.off:
        return 'OFF';
    }
  }
}

class EmergencyContact {
  final String name;
  final String phone;

  const EmergencyContact({
    required this.name,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
    );
  }
}

class MedicineReminder {
  final String medicineName;
  final String timeText;

  const MedicineReminder({
    required this.medicineName,
    required this.timeText,
  });

  Map<String, dynamic> toJson() => {
        'medicineName': medicineName,
        'timeText': timeText,
      };

  factory MedicineReminder.fromJson(Map<String, dynamic> json) {
    return MedicineReminder(
      medicineName: (json['medicineName'] ?? '').toString(),
      timeText: (json['timeText'] ?? '').toString(),
    );
  }
}

class AppSettingsService {
  AppSettingsService._();

  static final AppSettingsService instance = AppSettingsService._();

  static const String _languageKey = 'app_language';
  static const String _alertModeKey = 'alert_mode';
  static const String _autoSensorAlertsKey = 'auto_sensor_alerts';
  static const String _themeModeKey = 'theme_mode';
  static const String _fontScaleKey = 'font_scale';
  static const String _ackTimeoutKey = 'ack_timeout_seconds';
  static const String _requireAckKey = 'require_acknowledgement';
  static const String _contactsKey = 'emergency_contacts';
  static const String _medicineKey = 'medicine_reminders';
  static const String _serverUrlKey = 'server_url';

  final ValueNotifier<AppLanguage> language =
      ValueNotifier<AppLanguage>(AppLanguage.english);

  final ValueNotifier<AlertMode> alertMode =
      ValueNotifier<AlertMode>(AlertMode.soundAndVibration);

  final ValueNotifier<bool> autoSensorAlerts = ValueNotifier<bool>(true);

  final ValueNotifier<AppThemeMode> themeMode =
      ValueNotifier<AppThemeMode>(AppThemeMode.system);

  final ValueNotifier<double> fontScale = ValueNotifier<double>(1.0);

  final ValueNotifier<int> acknowledgementTimeoutSeconds =
      ValueNotifier<int>(30);

  final ValueNotifier<bool> requireAcknowledgement = ValueNotifier<bool>(true);

  final ValueNotifier<List<EmergencyContact>> emergencyContacts =
      ValueNotifier<List<EmergencyContact>>(<EmergencyContact>[]);

  final ValueNotifier<List<MedicineReminder>> medicineReminders =
      ValueNotifier<List<MedicineReminder>>(<MedicineReminder>[]);

  final ValueNotifier<String> serverUrl =
      ValueNotifier<String>('http://192.168.1.6:8000');

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    final prefs = await SharedPreferences.getInstance();

    final String savedLanguage = prefs.getString(_languageKey) ?? 'en';
    final String savedAlertMode = prefs.getString(_alertModeKey) ?? 'BOTH';
    final bool savedAutoSensorAlerts =
        prefs.getBool(_autoSensorAlertsKey) ?? true;
    final String savedTheme = prefs.getString(_themeModeKey) ?? 'system';
    final double savedFontScale = prefs.getDouble(_fontScaleKey) ?? 1.0;
    final int savedAckTimeout = prefs.getInt(_ackTimeoutKey) ?? 30;
    final bool savedRequireAck = prefs.getBool(_requireAckKey) ?? true;
    final String savedServerUrl = prefs.getString(_serverUrlKey) ?? 'http://192.168.1.6:8000';

    language.value =
        savedLanguage == 'ar' ? AppLanguage.arabic : AppLanguage.english;

    alertMode.value = _modeFromCommand(savedAlertMode);
    autoSensorAlerts.value = savedAutoSensorAlerts;
    themeMode.value = _themeFromString(savedTheme);
    fontScale.value = savedFontScale.clamp(0.85, 1.45);
    acknowledgementTimeoutSeconds.value = savedAckTimeout.clamp(10, 120);
    requireAcknowledgement.value = savedRequireAck;
    emergencyContacts.value = _readContacts(prefs.getString(_contactsKey));
    medicineReminders.value = _readMedicine(prefs.getString(_medicineKey));
    serverUrl.value = savedServerUrl;

    _initialized = true;
  }


  Future<void> setServerUrl(String value) async {
    final fixed = value.trim().isEmpty ? 'http://192.168.1.6:8000' : value.trim();
    serverUrl.value = fixed;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverUrlKey, fixed);
  }

  Future<void> setLanguage(AppLanguage value) async {
    language.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _languageKey,
      value == AppLanguage.arabic ? 'ar' : 'en',
    );
  }

  Future<void> setAlertMode(AlertMode value) async {
    alertMode.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_alertModeKey, value.command);
  }

  Future<void> setAutoSensorAlerts(bool value) async {
    autoSensorAlerts.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSensorAlertsKey, value);
  }

  Future<void> setThemeMode(AppThemeMode value) async {
    themeMode.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, _themeToString(value));
  }

  Future<void> setFontScale(double value) async {
    final fixed = value.clamp(0.85, 1.45);
    fontScale.value = fixed;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontScaleKey, fixed);
  }

  Future<void> setAcknowledgementTimeoutSeconds(int value) async {
    final fixed = value.clamp(10, 120);
    acknowledgementTimeoutSeconds.value = fixed;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_ackTimeoutKey, fixed);
  }

  Future<void> setRequireAcknowledgement(bool value) async {
    requireAcknowledgement.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_requireAckKey, value);
  }

  Future<void> addEmergencyContact(EmergencyContact contact) async {
    final cleanedName = contact.name.trim();
    final cleanedPhone = contact.phone.trim();

    if (cleanedPhone.isEmpty) return;

    final updated = List<EmergencyContact>.from(emergencyContacts.value)
      ..add(EmergencyContact(
        name: cleanedName.isEmpty ? 'Emergency Contact' : cleanedName,
        phone: cleanedPhone,
      ));

    emergencyContacts.value = updated;
    await _saveContacts(updated);
  }

  Future<void> removeEmergencyContact(int index) async {
    final updated = List<EmergencyContact>.from(emergencyContacts.value);
    if (index < 0 || index >= updated.length) return;
    updated.removeAt(index);

    emergencyContacts.value = updated;
    await _saveContacts(updated);
  }

  Future<void> addMedicineReminder(MedicineReminder reminder) async {
    final name = reminder.medicineName.trim();
    final time = reminder.timeText.trim();

    if (name.isEmpty || time.isEmpty) return;

    final updated = List<MedicineReminder>.from(medicineReminders.value)
      ..add(MedicineReminder(medicineName: name, timeText: time));

    medicineReminders.value = updated;
    await _saveMedicine(updated);
  }

  Future<void> removeMedicineReminder(int index) async {
    final updated = List<MedicineReminder>.from(medicineReminders.value);
    if (index < 0 || index >= updated.length) return;
    updated.removeAt(index);

    medicineReminders.value = updated;
    await _saveMedicine(updated);
  }

  Future<void> _saveContacts(List<EmergencyContact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _contactsKey,
      jsonEncode(contacts.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _saveMedicine(List<MedicineReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _medicineKey,
      jsonEncode(reminders.map((item) => item.toJson()).toList()),
    );
  }

  List<EmergencyContact> _readContacts(String? raw) {
    if (raw == null || raw.isEmpty) return <EmergencyContact>[];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => EmergencyContact.fromJson(item as Map<String, dynamic>))
          .where((item) => item.phone.trim().isNotEmpty)
          .toList();
    } catch (_) {
      return <EmergencyContact>[];
    }
  }

  List<MedicineReminder> _readMedicine(String? raw) {
    if (raw == null || raw.isEmpty) return <MedicineReminder>[];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => MedicineReminder.fromJson(item as Map<String, dynamic>))
          .where((item) => item.medicineName.trim().isNotEmpty)
          .toList();
    } catch (_) {
      return <MedicineReminder>[];
    }
  }

  AlertMode _modeFromCommand(String command) {
    switch (command) {
      case 'VIB':
        return AlertMode.vibrationOnly;
      case 'SOUND':
        return AlertMode.soundOnly;
      case 'BOTH':
        return AlertMode.soundAndVibration;
      case 'OFF':
        return AlertMode.off;
      default:
        return AlertMode.soundAndVibration;
    }
  }

  AppThemeMode _themeFromString(String value) {
    switch (value) {
      case 'light':
        return AppThemeMode.light;
      case 'dark':
        return AppThemeMode.dark;
      default:
        return AppThemeMode.system;
    }
  }

  String _themeToString(AppThemeMode value) {
    switch (value) {
      case AppThemeMode.light:
        return 'light';
      case AppThemeMode.dark:
        return 'dark';
      case AppThemeMode.system:
        return 'system';
    }
  }
}

class AppText {
  final AppLanguage language;

  const AppText(this.language);

  bool get isArabic => language == AppLanguage.arabic;

  String get sensorSettings => isArabic ? 'إعدادات الجهاز' : 'Device Settings';
  String get sensorConnected => isArabic ? 'الجهاز متصل' : 'Device Connected';
  String get notSyncedYet => isArabic ? 'لم تتم المزامنة بعد' : 'Not synced yet';
  String get lastSynced => isArabic ? 'آخر مزامنة' : 'Last Synced';
  String get today => isArabic ? 'اليوم' : 'Today';
  String get languageTitle => isArabic ? 'اللغة' : 'Language';
  String get languageSubtitle => isArabic ? 'غيّر لغة صفحة الإعدادات' : 'Change settings screen language';
  String get english => isArabic ? 'English' : 'English';
  String get arabic => isArabic ? 'العربية' : 'Arabic';
  String get alertMode => isArabic ? 'طريقة التنبيه' : 'Alert Mode';
  String get alertModeSubtitle => isArabic ? 'اختار اهتزاز فقط أو صوت أو الاثنين' : 'Choose vibration only, sound only, or both';
  String get vibrationOnly => isArabic ? 'اهتزاز فقط' : 'Vibration only';
  String get soundOnly => isArabic ? 'صوت فقط' : 'Sound only';
  String get soundAndVibration => isArabic ? 'صوت + اهتزاز' : 'Sound + vibration';
  String get off => isArabic ? 'إيقاف' : 'Off';
  String get sensorAutoAlerts => isArabic ? 'تنبيه تلقائي مع الحساس' : 'Automatic sensor alerts';
  String get sensorAutoAlertsSubtitle => isArabic ? 'عند توقع التجمّد، الجهاز ينبه حسب الوضع المختار' : 'When freezing is predicted, the device alerts using the selected mode';
  String get alertVolume => isArabic ? 'قوة الصوت' : 'Alert Volume';
  String get alertVolumeSubtitle => isArabic ? 'تحكم في البازر من التطبيق' : 'Control buzzer from the app';
  String get vibrationStrength => isArabic ? 'قوة الاهتزاز' : 'Vibration Strength';
  String get vibrationStrengthSubtitle => isArabic ? 'تحكم في الموتورين من التطبيق' : 'Control both vibration motors';
  String get low => isArabic ? 'منخفض' : 'Low';
  String get high => isArabic ? 'عالي' : 'High';
  String get testHardware => isArabic ? 'اختبار الهاردوير' : 'Test Hardware';
  String get testBuzzer => isArabic ? 'اختبار البازر' : 'Test Buzzer';
  String get testMotors => isArabic ? 'اختبار الموتورين' : 'Test Motors';
  String get testAll => isArabic ? 'اختبار الوضع' : 'Test mode';
  String get reconnect => isArabic ? 'إعادة الاتصال' : 'Reconnect';
  String get freezingStatus => isArabic ? 'حالة التجمّد' : 'Freezing status';
  String get predicted => isArabic ? 'متوقع' : 'Predicted';
  String get stable => isArabic ? 'مستقر' : 'Stable';
  String get appearance => isArabic ? 'المظهر وحجم الخط' : 'Appearance & text size';
  String get appearanceSubtitle => isArabic ? 'دارك مود وخط أكبر لكبار السن' : 'Dark mode and larger text for older adults';
  String get systemTheme => isArabic ? 'حسب النظام' : 'System';
  String get lightTheme => isArabic ? 'فاتح' : 'Light';
  String get darkTheme => isArabic ? 'داكن' : 'Dark';
  String get textSize => isArabic ? 'حجم الخط' : 'Text size';
  String get acknowledgement => isArabic ? 'تأكيد استلام التنبيه' : 'Alert acknowledgement';
  String get acknowledgementSubtitle => isArabic ? 'المريض يضغط زر أو يخبط رجله مرتين لتأكيد أنه انتبه' : 'Patient taps the app button or double-taps the foot to confirm awareness';
  String get requireAck => isArabic ? 'اطلب تأكيد من المريض' : 'Require patient confirmation';
  String get ackTimeout => isArabic ? 'مهلة التأكيد' : 'Confirmation timeout';
  String get seconds => isArabic ? 'ثانية' : 'sec';
  String get emergencyContacts => isArabic ? 'أرقام الطوارئ' : 'Emergency contacts';
  String get emergencyContactsSubtitle => isArabic ? 'لو مفيش تأكيد، التطبيق يستخدم أول رقم للطوارئ' : 'If there is no confirmation, the app uses the first emergency number';
  String get contactName => isArabic ? 'اسم الشخص' : 'Contact name';
  String get phoneNumber => isArabic ? 'رقم الموبايل' : 'Phone number';
  String get addContact => isArabic ? 'إضافة رقم' : 'Add contact';
  String get noContacts => isArabic ? 'لا توجد أرقام بعد' : 'No contacts yet';
  String get medicationReminders => isArabic ? 'مواعيد الدواء' : 'Medication reminders';
  String get medicationRemindersSubtitle => isArabic ? 'سجّل مواعيد الدواء كمنبهات داخل التطبيق' : 'Save medication times as in-app reminders';
  String get medicineName => isArabic ? 'اسم الدواء' : 'Medicine name';
  String get timeExample => isArabic ? 'الوقت مثل 08:00 PM' : 'Time e.g. 08:00 PM';
  String get addMedicine => isArabic ? 'إضافة ميعاد' : 'Add reminder';
  String get noMedicine => isArabic ? 'لا توجد مواعيد دواء' : 'No medication reminders';
  String get wearGuide => isArabic ? 'طريقة لبس الجهاز' : 'How to wear the device';
  String get wearGuideText => isArabic
      ? 'ثبت الحساس أعلى الكاحل. ضع موتور اهتزاز ناحية اليمين وآخر ناحية الشمال حتى يشعر المريض بالتنبيه بوضوح. اجعل الأسلاك بعيدة عن الأرض والحذاء.'
      : 'Fix the sensor above the ankle. Place one vibration motor on the right side and one on the left side so the patient feels the alert clearly. Keep wires away from the floor and shoe.';
  String get batteryAlerts => isArabic ? 'تنبيهات البطارية' : 'Battery alerts';
  String get batteryAlertsText => isArabic
      ? 'عند 10% يظهر تنبيه شحن، وعند 5% يظهر تنبيه عاجل. يحتاج الهارد لإرسال BAT:10 أو BAT:5 من ESP32.'
      : 'At 10% the app shows a charging warning, and at 5% it shows a critical warning. The ESP32 should send BAT:10 or BAT:5.';
  String get serverConnection => isArabic ? 'اتصال السيرفر' : 'Server connection';
  String get serverSubtitle => isArabic ? 'غيّر رابط FastAPI واختبر الاتصال وارفع الداتا' : 'Change FastAPI URL, test connection, and upload data';
  String get serverUrl => isArabic ? 'رابط السيرفر' : 'Server URL';
  String get checkServer => isArabic ? 'اختبار السيرفر' : 'Check server';
  String get uploadDataset => isArabic ? 'رفع الداتا' : 'Upload dataset';
  String get connected => isArabic ? 'متصل' : 'Connected';
  String get offline => isArabic ? 'غير متصل' : 'Offline';
  String get saved => isArabic ? 'تم الحفظ' : 'Saved';
  String get noDatasetYet => isArabic ? 'لا توجد داتا كافية للرفع' : 'No dataset yet to upload';
  String get noFogWording => isArabic ? 'واجهة التطبيق تستخدم اسم Freezing بدل المصطلحات الطبية المعقدة.' : 'The app uses Freezing wording instead of complex medical labels.';
}
