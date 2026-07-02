import 'package:flutter/material.dart';

import '../../core/app_assets.dart';
import '../../core/app_colors.dart';
import '../../models/ankle_sensor_status.dart';
import '../../services/app_settings_service.dart';
import '../../services/esp32_bluetooth_service.dart';
import '../../services/server_api_service.dart';

class SensorSettingsScreen extends StatefulWidget {
  const SensorSettingsScreen({super.key});

  @override
  State<SensorSettingsScreen> createState() => _SensorSettingsScreenState();
}

class _SensorSettingsScreenState extends State<SensorSettingsScreen> {
  double _alertVolume = 10;
  double _vibrationStrength = 0.50;

  AppSettingsService get _settings => AppSettingsService.instance;
  Esp32BluetoothService get _bluetooth => Esp32BluetoothService.instance;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: _settings.language,
      builder: (context, language, _) {
        final text = AppText(language);
        final textDirection = text.isArabic ? TextDirection.rtl : TextDirection.ltr;

        return Directionality(
          textDirection: textDirection,
          child: Scaffold(
            backgroundColor: AppColors.pageBackground(context),
            body: SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  34 + MediaQuery.of(context).viewPadding.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PageHeader(
                      title: text.sensorSettings,
                      onBack: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 22),
                    StreamBuilder<AnkleSensorStatus>(
                      stream: _bluetooth.statusStream,
                      initialData: _bluetooth.currentStatus,
                      builder: (context, snapshot) {
                        final status = snapshot.data ?? AnkleSensorStatus.initial();

                        return _RealSensorStatusCard(
                          status: status,
                          text: text,
                          onReconnect: () {
                            _bluetooth.connectToEsp32();
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _LanguageCard(text: text),
                    const SizedBox(height: 12),
                    _AppearanceCard(text: text),
                    const SizedBox(height: 12),
                    _ServerConnectionCard(
                      text: text,
                      patientId: 'P001',
                    ),
                    const SizedBox(height: 12),
                    _AlertModeCard(
                      text: text,
                      onChanged: (mode) async {
                        await _settings.setAlertMode(mode);
                        await _bluetooth.setAlertMode(mode.command);
                      },
                    ),
                    const SizedBox(height: 12),
                    _AutoSensorCard(
                      text: text,
                      onChanged: (enabled) async {
                        await _settings.setAutoSensorAlerts(enabled);
                        await _bluetooth.setAutoSensorAlerts(enabled);
                      },
                    ),
                    const SizedBox(height: 12),
                    _SliderCard(
                      icon: Icons.volume_up_outlined,
                      title: text.alertVolume,
                      subtitle: text.alertVolumeSubtitle,
                      value: _alertVolume,
                      min: 0,
                      max: 10,
                      divisions: 10,
                      valueLabel: _alertVolume.round().toString(),
                      onChanged: (value) {
                        setState(() {
                          _alertVolume = value;
                        });

                        final int frequency = 600 + (value * 240).round();
                        _bluetooth.setBuzzerFrequency(frequency);
                      },
                    ),
                    const SizedBox(height: 12),
                    _SliderCard(
                      icon: Icons.vibration_outlined,
                      title: text.vibrationStrength,
                      subtitle: text.vibrationStrengthSubtitle,
                      value: _vibrationStrength,
                      min: 0,
                      max: 1,
                      divisions: 10,
                      valueLabel: _vibrationStrength < 0.5 ? text.low : text.high,
                      onChanged: (value) {
                        setState(() {
                          _vibrationStrength = value;
                        });

                        final int motorValue = (value * 255).round();
                        _bluetooth.setMotorStrength(motorValue);
                      },
                    ),
                    const SizedBox(height: 12),
                    _HardwareTestCard(
                      text: text,
                      alertVolume: _alertVolume,
                      vibrationStrength: _vibrationStrength,
                    ),
                    const SizedBox(height: 12),
                    _AcknowledgementCard(text: text),
                    const SizedBox(height: 12),
                    _EmergencyContactsCard(text: text),
                    const SizedBox(height: 12),
                    _MedicationReminderCard(text: text),
                    const SizedBox(height: 12),
                    _WearGuideCard(text: text),
                    const SizedBox(height: 12),
                    _BatteryInfoCard(text: text),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _PageHeader({
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 34,
              minHeight: 34,
            ),
            icon: const Icon(
              Icons.arrow_back,
              size: 30,
              color: Colors.black,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RealSensorStatusCard extends StatelessWidget {
  final AnkleSensorStatus status;
  final AppText text;
  final VoidCallback onReconnect;

  const _RealSensorStatusCard({
    required this.status,
    required this.text,
    required this.onReconnect,
  });

  String _formatLastSynced(DateTime? date) {
    if (date == null) return text.notSyncedYet;

    final int hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;

    final String minute = date.minute.toString().padLeft(2, '0');
    final String period = date.hour >= 12 ? 'PM' : 'AM';

    return '${text.lastSynced}: ${text.today}, $hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final bool isConnected = status.isConnected;

    return SizedBox(
      width: double.infinity,
      height: 119,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onReconnect,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderGrey),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 54,
                  child: Opacity(
                    opacity: isConnected ? 1 : 0.35,
                    child: Image.asset(
                      AppAssets.bluetooth,
                      width: 48,
                      height: 48,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.bluetooth,
                          color: isConnected ? AppColors.green : AppColors.bodyGrey,
                          size: 48,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isConnected ? text.sensorConnected : status.message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isConnected ? AppColors.green : AppColors.red,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        status.deviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _formatLastSynced(status.lastSyncedAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.bodyGrey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 78,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            Icons.battery_6_bar,
                            size: 17,
                            color: isConnected ? AppColors.green : AppColors.bodyGrey,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            isConnected ? (status.batteryLevel == null ? '--' : '${status.batteryLevel}%') : '--',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        status.fogDetected ? '${text.freezingStatus}: ${text.predicted}' : '${text.freezingStatus}: ${text.stable}',
                        maxLines: 1,
                        style: TextStyle(
                          color: status.fogDetected ? AppColors.red : AppColors.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        status.motionValue == null ? 'M: --' : 'M: ${status.motionValue}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.bodyGrey,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final AppText text;

  const _LanguageCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;

    return _SettingsCard(
      icon: Icons.language,
      title: text.languageTitle,
      subtitle: text.languageSubtitle,
      child: ValueListenableBuilder<AppLanguage>(
        valueListenable: settings.language,
        builder: (context, language, _) {
          return DropdownButtonFormField<AppLanguage>(
            value: language,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: [
              DropdownMenuItem(
                value: AppLanguage.english,
                child: Text(text.english),
              ),
              DropdownMenuItem(
                value: AppLanguage.arabic,
                child: Text(text.arabic),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                settings.setLanguage(value);
              }
            },
          );
        },
      ),
    );
  }
}


class _AppearanceCard extends StatelessWidget {
  final AppText text;

  const _AppearanceCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;

    return _SettingsCard(
      icon: Icons.dark_mode_outlined,
      title: text.appearance,
      subtitle: text.appearanceSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueListenableBuilder<AppThemeMode>(
            valueListenable: settings.themeMode,
            builder: (context, mode, _) {
              return DropdownButtonFormField<AppThemeMode>(
                value: mode,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: [
                  DropdownMenuItem(value: AppThemeMode.system, child: Text(text.systemTheme)),
                  DropdownMenuItem(value: AppThemeMode.light, child: Text(text.lightTheme)),
                  DropdownMenuItem(value: AppThemeMode.dark, child: Text(text.darkTheme)),
                ],
                onChanged: (value) {
                  if (value != null) settings.setThemeMode(value);
                },
              );
            },
          ),
          const SizedBox(height: 12),
          Text(text.textSize, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryText(context))),
          ValueListenableBuilder<double>(
            valueListenable: settings.fontScale,
            builder: (context, value, _) {
              return Slider(
                value: value,
                min: 0.85,
                max: 1.45,
                divisions: 12,
                label: '${(value * 100).round()}%',
                onChanged: settings.setFontScale,
              );
            },
          ),
        ],
      ),
    );
  }
}


class _ServerConnectionCard extends StatefulWidget {
  final AppText text;
  final String patientId;

  const _ServerConnectionCard({
    required this.text,
    required this.patientId,
  });

  @override
  State<_ServerConnectionCard> createState() => _ServerConnectionCardState();
}

class _ServerConnectionCardState extends State<_ServerConnectionCard> {
  late final TextEditingController _controller;
  bool _checking = false;
  bool _uploading = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: AppSettingsService.instance.serverUrl.value,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveUrl() async {
    await AppSettingsService.instance.setServerUrl(_controller.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.text.saved)),
    );
  }

  Future<void> _checkServer() async {
    setState(() {
      _checking = true;
      _status = null;
    });

    await AppSettingsService.instance.setServerUrl(_controller.text);
    final ok = await ServerApiService.instance.pingServer();

    if (!mounted) return;
    setState(() {
      _checking = false;
      _status = ok ? widget.text.connected : widget.text.offline;
    });
  }

  Future<void> _uploadDataset() async {
    setState(() {
      _uploading = true;
      _status = null;
    });

    await AppSettingsService.instance.setServerUrl(_controller.text);
    final result = await ServerApiService.instance.uploadDataset(
      patientId: widget.patientId,
    );

    if (!mounted) return;
    setState(() {
      _uploading = false;
      _status = (result['ok'] == true)
          ? 'Uploaded: ${result['filename'] ?? 'dataset.csv'}'
          : (result['message'] ?? widget.text.noDatasetYet).toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;

    return _SettingsCard(
      icon: Icons.cloud_sync_outlined,
      title: text.serverConnection,
      subtitle: text.serverSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: text.serverUrl,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.save_outlined),
                onPressed: _saveUrl,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: _checking ? null : _checkServer,
                icon: _checking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.wifi_tethering_outlined),
                label: Text(text.checkServer),
              ),
              ElevatedButton.icon(
                onPressed: _uploading ? null : _uploadDataset,
                icon: _uploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file_outlined),
                label: Text(text.uploadDataset),
              ),
            ],
          ),
          if (_status != null) ...[
            const SizedBox(height: 10),
            Text(
              _status!,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _status == text.connected || _status!.startsWith('Uploaded')
                    ? AppColors.successGreen
                    : AppColors.red,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertModeCard extends StatelessWidget {
  final AppText text;
  final ValueChanged<AlertMode> onChanged;

  const _AlertModeCard({
    required this.text,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;

    return _SettingsCard(
      icon: Icons.notifications_active_outlined,
      title: text.alertMode,
      subtitle: text.alertModeSubtitle,
      child: ValueListenableBuilder<AlertMode>(
        valueListenable: settings.alertMode,
        builder: (context, mode, _) {
          return Column(
            children: [
              _ModeTile(
                text: text.vibrationOnly,
                icon: Icons.vibration,
                selected: mode == AlertMode.vibrationOnly,
                onTap: () => onChanged(AlertMode.vibrationOnly),
              ),
              _ModeTile(
                text: text.soundOnly,
                icon: Icons.volume_up_outlined,
                selected: mode == AlertMode.soundOnly,
                onTap: () => onChanged(AlertMode.soundOnly),
              ),
              _ModeTile(
                text: text.soundAndVibration,
                icon: Icons.notifications_active,
                selected: mode == AlertMode.soundAndVibration,
                onTap: () => onChanged(AlertMode.soundAndVibration),
              ),
              _ModeTile(
                text: text.off,
                icon: Icons.notifications_off_outlined,
                selected: mode == AlertMode.off,
                onTap: () => onChanged(AlertMode.off),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AutoSensorCard extends StatelessWidget {
  final AppText text;
  final ValueChanged<bool> onChanged;

  const _AutoSensorCard({
    required this.text,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;

    return ValueListenableBuilder<bool>(
      valueListenable: settings.autoSensorAlerts,
      builder: (context, enabled, _) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.borderGrey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SwitchListTile(
            value: enabled,
            onChanged: onChanged,
            secondary: const Icon(Icons.sensors, color: Colors.black),
            title: Text(
              text.sensorAutoAlerts,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(
              text.sensorAutoAlertsSubtitle,
              style: const TextStyle(
                color: AppColors.bodyGrey,
                fontSize: 12,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ModeTile extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTile({
    required this.text,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFDDEEFF) : const Color(0xFFF7F9FB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.borderGrey,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: selected ? AppColors.primaryBlue : Colors.black),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: selected ? AppColors.primaryBlue : Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.primaryBlue, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(context),
        border: Border.all(color: AppColors.border(context)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(AppColors.isDark(context) ? 0.18 : 0.03),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.icon(context), size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColors.primaryText(context),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.secondaryText(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _HardwareTestCard extends StatelessWidget {
  final AppText text;
  final double alertVolume;
  final double vibrationStrength;

  const _HardwareTestCard({
    required this.text,
    required this.alertVolume,
    required this.vibrationStrength,
  });

  @override
  Widget build(BuildContext context) {
    final bluetooth = Esp32BluetoothService.instance;
    final int buzzerValue = (alertVolume * 25.5).round();
    final int motorValue = (vibrationStrength * 255).round();

    return _SettingsCard(
      icon: Icons.construction_outlined,
      title: text.testHardware,
      subtitle: 'BZ / M1 / M2',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ElevatedButton.icon(
            onPressed: () async {
              await bluetooth.setBuzzer(buzzerValue == 0 ? 255 : buzzerValue);
              await Future.delayed(const Duration(milliseconds: 700));
              await bluetooth.setBuzzer(0);
            },
            icon: const Icon(Icons.volume_up_outlined),
            label: Text(text.testBuzzer),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final int value = motorValue == 0 ? 255 : motorValue;
              await bluetooth.setMotor1(value);
              await bluetooth.setMotor2(value);
              await Future.delayed(const Duration(milliseconds: 900));
              await bluetooth.setMotor1(0);
              await bluetooth.setMotor2(0);
            },
            icon: const Icon(Icons.vibration_outlined),
            label: Text(text.testMotors),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await bluetooth.testAlertMode();
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(text.testAll),
          ),
        ],
      ),
    );
  }
}


class _AcknowledgementCard extends StatelessWidget {
  final AppText text;

  const _AcknowledgementCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;
    final bluetooth = Esp32BluetoothService.instance;

    return _SettingsCard(
      icon: Icons.touch_app_outlined,
      title: text.acknowledgement,
      subtitle: text.acknowledgementSubtitle,
      child: Column(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: settings.requireAcknowledgement,
            builder: (context, enabled, _) {
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: enabled,
                title: Text(text.requireAck),
                onChanged: settings.setRequireAcknowledgement,
              );
            },
          ),
          ValueListenableBuilder<int>(
            valueListenable: settings.acknowledgementTimeoutSeconds,
            builder: (context, seconds, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${text.ackTimeout}: $seconds ${text.seconds}'),
                  Slider(
                    value: seconds.toDouble(),
                    min: 10,
                    max: 120,
                    divisions: 11,
                    label: '$seconds ${text.seconds}',
                    onChanged: (value) => settings.setAcknowledgementTimeoutSeconds(value.round()),
                  ),
                ],
              );
            },
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: bluetooth.acknowledgeAlert,
              icon: const Icon(Icons.check_circle_outline),
              label: Text(text.isArabic ? 'أنا بخير / تم الانتباه' : 'I am OK / Acknowledged'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyContactsCard extends StatefulWidget {
  final AppText text;

  const _EmergencyContactsCard({required this.text});

  @override
  State<_EmergencyContactsCard> createState() => _EmergencyContactsCardState();
}

class _EmergencyContactsCardState extends State<_EmergencyContactsCard> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;
    final text = widget.text;

    return _SettingsCard(
      icon: Icons.emergency_share_outlined,
      title: text.emergencyContacts,
      subtitle: text.emergencyContactsSubtitle,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: text.contactName,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: text.phoneNumber,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await settings.addEmergencyContact(
                  EmergencyContact(
                    name: _nameController.text,
                    phone: _phoneController.text,
                  ),
                );
                _nameController.clear();
                _phoneController.clear();
              },
              icon: const Icon(Icons.add_call),
              label: Text(text.addContact),
            ),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<List<EmergencyContact>>(
            valueListenable: settings.emergencyContacts,
            builder: (context, contacts, _) {
              if (contacts.isEmpty) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Text(text.noContacts, style: const TextStyle(color: AppColors.bodyGrey)),
                );
              }
              return Column(
                children: [
                  for (int i = 0; i < contacts.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.phone),
                      title: Text(contacts[i].name),
                      subtitle: Text(contacts[i].phone),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => settings.removeEmergencyContact(i),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MedicationReminderCard extends StatefulWidget {
  final AppText text;

  const _MedicationReminderCard({required this.text});

  @override
  State<_MedicationReminderCard> createState() => _MedicationReminderCardState();
}

class _MedicationReminderCardState extends State<_MedicationReminderCard> {
  final _medicineController = TextEditingController();
  final _timeController = TextEditingController();

  @override
  void dispose() {
    _medicineController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;
    final text = widget.text;

    return _SettingsCard(
      icon: Icons.medication_outlined,
      title: text.medicationReminders,
      subtitle: text.medicationRemindersSubtitle,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _medicineController,
                  decoration: InputDecoration(
                    labelText: text.medicineName,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _timeController,
                  decoration: InputDecoration(
                    labelText: text.timeExample,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await settings.addMedicineReminder(
                  MedicineReminder(
                    medicineName: _medicineController.text,
                    timeText: _timeController.text,
                  ),
                );
                _medicineController.clear();
                _timeController.clear();
              },
              icon: const Icon(Icons.alarm_add),
              label: Text(text.addMedicine),
            ),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<List<MedicineReminder>>(
            valueListenable: settings.medicineReminders,
            builder: (context, reminders, _) {
              if (reminders.isEmpty) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Text(text.noMedicine, style: const TextStyle(color: AppColors.bodyGrey)),
                );
              }
              return Column(
                children: [
                  for (int i = 0; i < reminders.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.alarm),
                      title: Text(reminders[i].medicineName),
                      subtitle: Text(reminders[i].timeText),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => settings.removeMedicineReminder(i),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WearGuideCard extends StatelessWidget {
  final AppText text;

  const _WearGuideCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      icon: Icons.accessibility_new_outlined,
      title: text.wearGuide,
      subtitle: text.noFogWording,
      child: Text(
        text.wearGuideText,
        style: const TextStyle(height: 1.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _BatteryInfoCard extends StatelessWidget {
  final AppText text;

  const _BatteryInfoCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      icon: Icons.battery_alert_outlined,
      title: text.batteryAlerts,
      subtitle: '10% / 5%',
      child: Text(
        text.batteryAlertsText,
        style: const TextStyle(height: 1.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String valueLabel;
  final ValueChanged<double> onChanged;

  const _SliderCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.valueLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 125,
      width: double.infinity,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.borderGrey),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 54,
              child: Icon(
                icon,
                size: 34,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDDEEFF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          valueLabel,
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.bodyGrey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 16,
                      ),
                    ),
                    child: Slider(
                      value: value,
                      min: min,
                      max: max,
                      divisions: divisions,
                      label: valueLabel,
                      onChanged: onChanged,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
