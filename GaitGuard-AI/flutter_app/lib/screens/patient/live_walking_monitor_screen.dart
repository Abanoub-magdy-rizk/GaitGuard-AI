import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/ankle_sensor_status.dart';
import '../../models/sensor_sample.dart';
import '../../services/app_settings_service.dart';
import '../../services/app_notification_service.dart';
import '../../services/esp32_bluetooth_service.dart';
import '../../services/walking_session_service.dart';
import '../../services/server_api_service.dart';

class LiveWalkingMonitorScreen extends StatefulWidget {
  final String patientId;

  const LiveWalkingMonitorScreen({
    super.key,
    required this.patientId,
  });

  @override
  State<LiveWalkingMonitorScreen> createState() => _LiveWalkingMonitorScreenState();
}

class _LiveWalkingMonitorScreenState extends State<LiveWalkingMonitorScreen> {
  bool _uploading = false;
  String? _message;
  StreamSubscription<AnkleSensorStatus>? _liveSub;
  final List<SensorSample> _liveSamples = <SensorSample>[];
  bool _dangerNotificationSent = false;
  bool _predicting = false;
  DateTime _lastPredictionAt = DateTime.fromMillisecondsSinceEpoch(0);

  AppSettingsService get _settings => AppSettingsService.instance;
  Esp32BluetoothService get _bluetooth => Esp32BluetoothService.instance;
  WalkingSessionService get _session => WalkingSessionService.instance;

  String _t(String en, String ar) => _settings.language.value == AppLanguage.arabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _bluetooth.initialize();
    _liveSub = _bluetooth.statusStream.listen(_onLiveStatus);
    _onLiveStatus(_bluetooth.currentStatus);
  }

  @override
  void dispose() {
    _liveSub?.cancel();
    super.dispose();
  }

  void _onLiveStatus(AnkleSensorStatus status) {
    if (status.accX == null || status.accY == null || status.accZ == null) return;

    final sample = SensorSample(
      timestamp: DateTime.now(),
      accX: status.accX!,
      accY: status.accY!,
      accZ: status.accZ!,
      gyroX: status.gyroX ?? 0,
      gyroY: status.gyroY ?? 0,
      gyroZ: status.gyroZ ?? 0,
      prediction: status.prediction,
      probability: status.probability,
    );

    _liveSamples.add(sample);
    if (_liveSamples.length > 160) {
      _liveSamples.removeRange(0, _liveSamples.length - 160);
    }

    final danger = status.fogDetected || status.prediction.toLowerCase().contains('fog');
    if (danger && !_dangerNotificationSent) {
      _dangerNotificationSent = true;
      AppNotificationService.instance.showEmergencyNotification(
        title: 'GaitGuard Freezing Alert',
        body: 'High-risk movement detected. Please slow down and follow the cue.',
      );
    }
    if (!danger) {
      _dangerNotificationSent = false;
    }

    _maybePredictWithCnn();

    if (mounted) setState(() {});
  }

  Future<void> _maybePredictWithCnn() async {
    if (_predicting || _liveSamples.length < 128) return;
    if (DateTime.now().difference(_lastPredictionAt).inSeconds < 3) return;

    _predicting = true;
    _lastPredictionAt = DateTime.now();

    final window = _liveSamples
        .skip(_liveSamples.length - 128)
        .map((s) => <double>[s.accX, s.accY, s.accZ])
        .toList();

    final result = await ServerApiService.instance.predictCnnWindow(window);
    if (result['ok'] == true) {
      final label = (result['label'] ?? result['prediction'] ?? 'Walking').toString();
      final probabilityRaw = result['probability'];
      final probability = probabilityRaw is num ? probabilityRaw.toDouble() : double.tryParse('$probabilityRaw') ?? 0.0;
      await _bluetooth.applyServerPrediction(label, probability);
    }

    _predicting = false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: _settings.language,
      builder: (context, language, _) {
        final isArabic = language == AppLanguage.arabic;
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: AppColors.pageBackground(context),
            body: SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 22, 20, 30 + MediaQuery.of(context).viewPadding.bottom),
                children: [
                  _Header(
                    title: _t('Live Walking Monitor', 'مراقبة المشي المباشرة'),
                    onBack: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 18),
                  StreamBuilder<AnkleSensorStatus>(
                    stream: _bluetooth.statusStream,
                    initialData: _bluetooth.currentStatus,
                    builder: (context, snapshot) {
                      final status = snapshot.data ?? AnkleSensorStatus.initial();
                      return Column(
                        children: [
                          _ConnectionCard(
                            status: status,
                            t: _t,
                            onConnect: () => _bluetooth.connectToEsp32(),
                            onRead: () => _bluetooth.requestSensorRead(),
                          ),
                          const SizedBox(height: 12),
                          _PredictionCard(status: status, t: _t),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<SensorSample>>(
                    stream: _session.samplesStream,
                    initialData: _session.samples,
                    builder: (context, snapshot) {
                      final samples = snapshot.data ?? const <SensorSample>[];
                      return Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: _t('Recorded Samples', 'العينات المسجلة'),
                              value: '${samples.length}',
                              icon: Icons.dataset_outlined,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MetricCard(
                              title: _t('FOG Events', 'أحداث التجمد'),
                              value: '${_session.events.length}',
                              icon: Icons.warning_amber_rounded,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _MovementChartCard(
                    samples: _liveSamples,
                    t: _t,
                  ),
                  const SizedBox(height: 12),
                  _ControlCard(
                    recording: _session.isRecording,
                    t: _t,
                    onStart: () {
                      _session.start();
                      setState(() => _message = _t('Session started. Incoming IMU readings will be recorded.', 'بدأت الجلسة. سيتم تسجيل قراءات الحساس القادمة.'));
                    },
                    onStop: () async {
                      await _session.stop();
                      setState(() => _message = _t('Session stopped', 'تم إيقاف الجلسة'));
                    },
                    onFreeze: () {
                      _session.confirmFreezeEvent();
                      setState(() => _message = _t('Freeze event saved from the last 20 seconds', 'تم حفظ حدث التجمد من آخر 20 ثانية'));
                    },
                    onRead: () => _bluetooth.requestSensorRead(),
                    onStopAll: () => _bluetooth.stopAll(),
                    onUpload: _uploading ? null : _upload,
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _message!,
                      style: TextStyle(
                        color: _message!.toLowerCase().contains('failed') || _message!.contains('فشل')
                            ? AppColors.red
                            : AppColors.successGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _HowItWorksCard(t: _t),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _upload() async {
    setState(() {
      _uploading = true;
      _message = null;
    });
    final result = await _session.uploadToServer(patientId: widget.patientId);
    if (!mounted) return;
    setState(() {
      _uploading = false;
      _message = result['ok'] == true
          ? _t('Uploaded successfully: ${result['filename'] ?? 'dataset.csv'}', 'تم الرفع بنجاح')
          : (result['message'] ?? _t('Upload failed', 'فشل الرفع')).toString();
    });
  }
}

class _Header extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _Header({required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          icon: Icon(Icons.arrow_back, color: AppColors.primaryText(context), size: 30),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(color: AppColors.primaryText(context), fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  final AnkleSensorStatus status;
  final String Function(String, String) t;
  final VoidCallback onConnect;
  final VoidCallback onRead;

  const _ConnectionCard({
    required this.status,
    required this.t,
    required this.onConnect,
    required this.onRead,
  });

  @override
  Widget build(BuildContext context) {
    final connected = status.isConnected;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                connected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                color: connected ? AppColors.green : AppColors.red,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      connected ? t('ESP32 connected', 'تم الاتصال بـ ESP32') : t('ESP32 not connected', 'ESP32 غير متصل'),
                      style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.w900, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status.message,
                      style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: onConnect,
                icon: const Icon(Icons.bluetooth_searching),
                label: Text(t('Connect', 'اتصال')),
              ),
              ElevatedButton.icon(
                onPressed: connected ? onRead : null,
                icon: const Icon(Icons.sensors),
                label: Text(t('Read Sensor', 'قراءة الحساس')),
              ),
            ],
          ),
          if (!connected) ...[
            const SizedBox(height: 10),
            Text(
              t(
                'Pair ESP32_FOG from Android Bluetooth settings first, then tap Connect.',
                'اعمل Pair للجهاز ESP32_FOG من إعدادات بلوتوث الموبايل أولًا، ثم اضغط اتصال.',
              ),
              style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _PredictionCard extends StatelessWidget {
  final AnkleSensorStatus status;
  final String Function(String, String) t;

  const _PredictionCard({required this.status, required this.t});

  @override
  Widget build(BuildContext context) {
    final isDanger = status.fogDetected;
    final prediction = status.prediction;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.online_prediction, color: isDanger ? AppColors.red : AppColors.green, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('Current Prediction', 'التنبؤ الحالي'), style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w700)),
                    Text(prediction, style: TextStyle(color: isDanger ? AppColors.red : AppColors.green, fontSize: 30, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              Text('${(status.probability * 100).round()}%', style: TextStyle(color: AppColors.primaryText(context), fontSize: 20, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: status.probability.clamp(0.0, 1.0).toDouble(),
              minHeight: 12,
              backgroundColor: AppColors.softCardBackground(context),
              color: isDanger ? AppColors.red : AppColors.green,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Acc: ${status.accX?.toStringAsFixed(2) ?? '--'}, ${status.accY?.toStringAsFixed(2) ?? '--'}, ${status.accZ?.toStringAsFixed(2) ?? '--'}',
            style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Gyro: ${status.gyroX?.toStringAsFixed(2) ?? '--'}, ${status.gyroY?.toStringAsFixed(2) ?? '--'}, ${status.gyroZ?.toStringAsFixed(2) ?? '--'}',
            style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MetricCard({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryBlue, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: AppColors.secondaryText(context), fontSize: 12, fontWeight: FontWeight.w700)),
                Text(value, style: TextStyle(color: AppColors.primaryText(context), fontSize: 24, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MovementChartCard extends StatelessWidget {
  final List<SensorSample> samples;
  final String Function(String, String) t;

  const _MovementChartCard({required this.samples, required this.t});

  @override
  Widget build(BuildContext context) {
    final values = samples.map((s) {
      final magnitude = math.sqrt(s.accX * s.accX + s.accY * s.accY + s.accZ * s.accZ);
      final dynamicMotion = (magnitude - 9.81).abs();
      return dynamicMotion < 0.08 ? 0.0 : dynamicMotion;
    }).toList();
    final lastValue = values.isEmpty ? 0.0 : values.last;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, color: AppColors.primaryBlue, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('Walking movement chart', 'شارت حركة المشي'), style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.w900, fontSize: 16)),
                    Text(t('Noise-filtered movement from MPU6050', 'حركة مفلترة من حساس MPU6050'), style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w600, fontSize: 12)),
                  ],
                ),
              ),
              Text(lastValue == 0 ? '--' : lastValue.toStringAsFixed(2), style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 160,
            width: double.infinity,
            child: values.length < 2
                ? Center(
                    child: Text(
                      t('Waiting for live IMU data...', 'في انتظار بيانات الحساس المباشرة...'),
                      style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w700),
                    ),
                  )
                : CustomPaint(
                    painter: _MovementChartPainter(
                      values: values,
                      lineColor: AppColors.primaryBlue,
                      gridColor: AppColors.border(context),
                      fillColor: AppColors.primaryBlue.withOpacity(AppColors.isDark(context) ? 0.22 : 0.10),
                      textColor: AppColors.secondaryText(context),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MovementChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color fillColor;
  final Color textColor;

  _MovementChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
    required this.fillColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintGrid = Paint()
      ..color = gridColor.withOpacity(0.7)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final range = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;

    Offset pointAt(int i) {
      final x = values.length == 1 ? 0.0 : size.width * i / (values.length - 1);
      final normalized = (values[i] - minV) / range;
      final y = size.height - (normalized * size.height);
      return Offset(x, y.clamp(0.0, size.height));
    }

    final path = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (int i = 1; i < values.length; i++) {
      final p = pointAt(i);
      path.lineTo(p.dx, p.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fillPath, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final last = pointAt(values.length - 1);
    canvas.drawCircle(last, 5, Paint()..color = lineColor);

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'min ${minV.toStringAsFixed(1)}   max ${maxV.toStringAsFixed(1)}',
        style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    textPainter.paint(canvas, const Offset(4, 4));
  }

  @override
  bool shouldRepaint(covariant _MovementChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.lineColor != lineColor || oldDelegate.gridColor != gridColor;
  }
}

class _ControlCard extends StatelessWidget {
  final bool recording;
  final String Function(String, String) t;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onFreeze;
  final VoidCallback onRead;
  final VoidCallback onStopAll;
  final VoidCallback? onUpload;

  const _ControlCard({
    required this.recording,
    required this.t,
    required this.onStart,
    required this.onStop,
    required this.onFreeze,
    required this.onRead,
    required this.onStopAll,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('Session Controls', 'التحكم في الجلسة'), style: TextStyle(color: AppColors.primaryText(context), fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(onPressed: recording ? null : onStart, icon: const Icon(Icons.play_arrow), label: Text(t('Start Session', 'ابدأ الجلسة'))),
              ElevatedButton.icon(onPressed: recording ? onStop : null, icon: const Icon(Icons.stop), label: Text(t('Stop', 'إيقاف'))),
              ElevatedButton.icon(onPressed: onFreeze, icon: const Icon(Icons.crisis_alert), label: Text(t('I had FOG', 'حدث تجمد'))),
              ElevatedButton.icon(onPressed: onRead, icon: const Icon(Icons.sensors), label: Text(t('Read Sensor', 'قراءة الحساس'))),
              ElevatedButton.icon(onPressed: onStopAll, icon: const Icon(Icons.power_settings_new), label: Text(t('Stop Hardware', 'إيقاف الهاردوير'))),
              ElevatedButton.icon(onPressed: onUpload, icon: const Icon(Icons.cloud_upload), label: Text(t('Upload Dataset', 'رفع البيانات'))),
            ],
          ),
        ],
      ),
    );
  }
}

class _HowItWorksCard extends StatelessWidget {
  final String Function(String, String) t;

  const _HowItWorksCard({required this.t});

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('How monitoring works', 'طريقة تشغيل المراقبة'), style: TextStyle(color: AppColors.primaryText(context), fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          const _Step('1', 'Pair ESP32_FOG with the phone Bluetooth.', 'اعمل Pair للجهاز ESP32_FOG مع بلوتوث الموبايل.'),
          const _Step('2', 'Open this page and tap Connect.', 'افتح الصفحة واضغط اتصال.'),
          const _Step('3', 'Live IMU readings will appear in the chart.', 'قراءات الحركة المباشرة ستظهر في الشارت.'),
          const _Step('4', 'Start Session to save the walking dataset.', 'اضغط ابدأ الجلسة لحفظ بيانات المشي.'),
          const _Step('5', 'If freezing happens, tap I had FOG then upload the dataset.', 'لو حدث تجمد اضغط حدث تجمد ثم ارفع البيانات.'),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String number;
  final String en;
  final String ar;

  const _Step(this.number, this.en, this.ar);

  @override
  Widget build(BuildContext context) {
    final isArabic = AppSettingsService.instance.language.value == AppLanguage.arabic;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(radius: 14, backgroundColor: AppColors.primaryBlue, child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          const SizedBox(width: 10),
          Expanded(child: Text(isArabic ? ar : en, style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(AppColors.isDark(context) ? 0.18 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
