import 'dart:async';

import '../models/ankle_sensor_status.dart';
import '../models/sensor_sample.dart';
import 'esp32_bluetooth_service.dart';
import 'server_api_service.dart';

class WalkingSessionService {
  WalkingSessionService._();

  static final WalkingSessionService instance = WalkingSessionService._();

  final List<SensorSample> _samples = <SensorSample>[];
  final List<SensorSample> _buffer = <SensorSample>[];
  final List<SensorSample> _events = <SensorSample>[];

  final StreamController<List<SensorSample>> _samplesController =
      StreamController<List<SensorSample>>.broadcast();

  Stream<List<SensorSample>> get samplesStream => _samplesController.stream;
  List<SensorSample> get samples => List.unmodifiable(_samples);
  List<SensorSample> get events => List.unmodifiable(_events);

  StreamSubscription<AnkleSensorStatus>? _sub;
  bool _recording = false;
  String _sessionId = 'S001';

  bool get isRecording => _recording;
  String get sessionId => _sessionId;

  void start({String? sessionId}) {
    _sessionId = sessionId ?? 'S${DateTime.now().millisecondsSinceEpoch}';
    _samples.clear();
    _buffer.clear();
    _events.clear();
    _recording = true;
    _sub?.cancel();
    _sub = Esp32BluetoothService.instance.statusStream.listen(_onStatus);
    Esp32BluetoothService.instance.startSessionOnEsp32();
    _samplesController.add(List.unmodifiable(_samples));
  }

  Future<void> stop() async {
    _recording = false;
    await Esp32BluetoothService.instance.stopSessionOnEsp32();
    await _sub?.cancel();
    _sub = null;
    _samplesController.add(List.unmodifiable(_samples));
  }

  void _onStatus(AnkleSensorStatus status) {
    if (!_recording) return;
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

    _samples.add(sample);
    _buffer.add(sample);

    final cutoff = DateTime.now().subtract(const Duration(seconds: 20));
    _buffer.removeWhere((x) => x.timestamp.isBefore(cutoff));

    _samplesController.add(List.unmodifiable(_samples));
  }

  void confirmFreezeEvent() {
    final eventId = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();

    for (final sample in _buffer) {
      final diff = now.difference(sample.timestamp).inSeconds;
      final label = diff > 3 ? 'Pre-FOG' : 'FOG';
      _events.add(sample.copyWith(label: label, eventId: eventId));
    }

    _samplesController.add(List.unmodifiable(_samples));
  }

  String exportCsv({required String patientId}) {
    final rows = <String>[
      'patient_id,session_id,timestamp,accX,accY,accZ,gyroX,gyroY,gyroZ,prediction,probability,label,event_id',
    ];

    final source = _events.isNotEmpty ? _events : _samples;
    rows.addAll(source.map((s) => s.toCsvRow(patientId, _sessionId)));
    return rows.join('\n');
  }

  Future<Map<String, dynamic>> uploadToServer({required String patientId}) async {
    final csv = exportCsv(patientId: patientId);
    if (_samples.isEmpty && _events.isEmpty) {
      return {'ok': false, 'message': 'No walking samples yet'};
    }
    return ServerApiService.instance.uploadCsvText(
      csvText: csv,
      filename: 'walking_${patientId}_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
  }
}
