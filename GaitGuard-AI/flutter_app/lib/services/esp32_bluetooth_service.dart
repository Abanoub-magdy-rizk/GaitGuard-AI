import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/ankle_sensor_status.dart';

class Esp32BluetoothService {
  Esp32BluetoothService._();

  static final Esp32BluetoothService instance = Esp32BluetoothService._();

  final StreamController<AnkleSensorStatus> _statusController =
      StreamController<AnkleSensorStatus>.broadcast();

  Stream<AnkleSensorStatus> get statusStream => _statusController.stream;

  AnkleSensorStatus _currentStatus = AnkleSensorStatus.initial();

  AnkleSensorStatus get currentStatus => _currentStatus;

  BluetoothConnection? _connection;
  StreamSubscription<Uint8List>? _inputSubscription;

  String _buffer = '';

  static const String targetDeviceName = 'ESP32_FOG';

  void _emit(AnkleSensorStatus status) {
    _currentStatus = status;
    _statusController.add(status);
  }

  Future<void> initialize() async {
    await _requestPermissions();

    final BluetoothState state =
        await FlutterBluetoothSerial.instance.state;

    final bool bluetoothOn = state == BluetoothState.STATE_ON;

    _emit(
      _currentStatus.copyWith(
        bluetoothOn: bluetoothOn,
        message: bluetoothOn ? 'Bluetooth is on' : 'Bluetooth is off',
      ),
    );

    if (!bluetoothOn) {
      await FlutterBluetoothSerial.instance.requestEnable();
    }

    await connectToEsp32();
  }

  Future<void> connectToEsp32() async {
    await _requestPermissions();

    if (_currentStatus.isConnected || _currentStatus.isConnecting) {
      return;
    }

    _emit(
      _currentStatus.copyWith(
        isConnecting: true,
        message: 'Searching for ESP32_FOG...',
      ),
    );

    try {
      final List<BluetoothDevice> bondedDevices =
          await FlutterBluetoothSerial.instance.getBondedDevices();

      BluetoothDevice? esp32Device;

      for (final device in bondedDevices) {
        if ((device.name ?? '').trim() == targetDeviceName) {
          esp32Device = device;
          break;
        }
      }

      if (esp32Device == null) {
        _emit(
          _currentStatus.copyWith(
            isConnecting: false,
            isConnected: false,
            message: 'ESP32_FOG not paired',
          ),
        );
        return;
      }

      final connection =
          await BluetoothConnection.toAddress(esp32Device.address);

      _connection = connection;

      _emit(
        _currentStatus.copyWith(
          bluetoothOn: true,
          isConnecting: false,
          isConnected: true,
          deviceName: esp32Device.name ?? targetDeviceName,
          message: 'Connected',
          lastSyncedAt: DateTime.now(),
        ),
      );

      _inputSubscription = connection.input?.listen(
        _onDataReceived,
        onDone: () {
          _handleDisconnected();
        },
        onError: (_) {
          _handleDisconnected();
        },
      );
    } catch (_) {
      _emit(
        _currentStatus.copyWith(
          isConnecting: false,
          isConnected: false,
          message: 'Connection failed',
        ),
      );
    }
  }

  void _onDataReceived(Uint8List data) {
    final text = utf8.decode(data, allowMalformed: true);
    _buffer += text;

    while (_buffer.contains('\n')) {
      final index = _buffer.indexOf('\n');
      final line = _buffer.substring(0, index).trim();
      _buffer = _buffer.substring(index + 1);

      _parseLine(line);
    }
  }

  void _parseLine(String line) {
    if (line.isEmpty) return;

    if (line.startsWith('FOG:') || line.startsWith('FREEZE:')) {
      final value = line.contains(':') ? line.split(':').last.trim() : '0';

      _emit(
        _currentStatus.copyWith(
          fogDetected: value == '1',
          lastSyncedAt: DateTime.now(),
          message: _currentStatus.isConnected ? 'Connected' : _currentStatus.message,
        ),
      );
      return;
    }

    if (line.startsWith('IMU:')) {
      final values = line.substring(4).split(',').map((e) => double.tryParse(e.trim())).toList();
      if (values.length >= 6 && values.every((e) => e != null)) {
        final accX = values[0]!;
        final accY = values[1]!;
        final accZ = values[2]!;
        final gyroX = values[3]!;
        final gyroY = values[4]!;
        final gyroZ = values[5]!;
        final magnitude = (accX * accX + accY * accY + accZ * accZ);
        final dynamicMotion = ((magnitude <= 0 ? 0.0 : (math.sqrt(magnitude) - 9.81).abs()) * 100).round();
        _emit(_currentStatus.copyWith(
          accX: accX,
          accY: accY,
          accZ: accZ,
          gyroX: gyroX,
          gyroY: gyroY,
          gyroZ: gyroZ,
          motionValue: dynamicMotion < 8 ? 0 : dynamicMotion,
          lastSyncedAt: DateTime.now(),
          message: 'Live IMU received',
        ));
      }
      return;
    }

    if (line.startsWith('PRED:')) {
      final parts = line.substring(5).split(',');
      final label = parts.isNotEmpty ? parts[0].trim() : 'Walking';
      final probability = parts.length > 1 ? (double.tryParse(parts[1].trim()) ?? 0.0) : 0.0;
      _emit(_currentStatus.copyWith(
        prediction: label,
        probability: probability.clamp(0.0, 1.0).toDouble(),
        fogDetected: label.toLowerCase().contains('fog') || label.toLowerCase().contains('pre'),
        lastSyncedAt: DateTime.now(),
        message: 'AI prediction received',
      ));
      return;
    }


    if (line.startsWith('BAT:')) {
      final rawValue = line.substring(4).trim();
      final battery = int.tryParse(rawValue);

      if (battery != null) {
        _emit(
          _currentStatus.copyWith(
            batteryLevel: battery.clamp(0, 100),
            lastSyncedAt: DateTime.now(),
            message: battery <= 5
                ? 'Critical battery'
                : battery <= 10
                    ? 'Low battery'
                    : 'Connected',
          ),
        );
      }
      return;
    }

    if (line.startsWith('ACK:')) {
      _emit(
        _currentStatus.copyWith(
          lastSyncedAt: DateTime.now(),
          message: 'Patient acknowledged',
        ),
      );
      return;
    }

    if (line.startsWith('M:')) {
      final rawValue = line.substring(2).trim();
      final motion = int.tryParse(rawValue);

      if (motion != null) {
        _emit(
          _currentStatus.copyWith(
            motionValue: motion,
            lastSyncedAt: DateTime.now(),
            message: 'Connected',
          ),
        );
      }
    }
  }

  Future<void> sendCommand(String command) async {
    final connection = _connection;

    if (connection == null || !_currentStatus.isConnected) {
      return;
    }

    connection.output.add(
      Uint8List.fromList(
        utf8.encode('$command\n'),
      ),
    );

    await connection.output.allSent;
  }

  Future<void> setMotorStrength(int value) async {
    await sendCommand('SET_MOTOR:${value.clamp(0, 255)}');
  }

  Future<void> setBuzzerFrequency(int frequencyHz) async {
    await sendCommand('SET_BUZZER:${frequencyHz.clamp(300, 5000)}');
  }

  Future<void> setMotor1(int value) async {
    await sendCommand('M1:${value.clamp(0, 255)}');
  }

  Future<void> setMotor2(int value) async {
    await sendCommand('M2:${value.clamp(0, 255)}');
  }

  Future<void> setBuzzer(int value) async {
    if (value <= 0) {
      await sendCommand('BZ:0');
    } else {
      final freq = 600 + (value.clamp(1, 255) * 12);
      await sendCommand('BZ:$freq');
    }
  }

  Future<void> testMotor1() async => sendCommand('TEST_MOTOR1');
  Future<void> testMotor2() async => sendCommand('TEST_MOTOR2');
  Future<void> testBuzzer() async => sendCommand('TEST_BUZZER');
  Future<void> testAll() async => sendCommand('TEST_ALL');

  Future<void> applyServerPrediction(String label, double probability) async {
    final normalized = label.trim().isEmpty ? 'Walking' : label.trim();
    final lower = normalized.toLowerCase();
    final danger = lower.contains('fog') || lower.contains('pre');
    _emit(_currentStatus.copyWith(
      prediction: normalized,
      probability: probability.clamp(0.0, 1.0).toDouble(),
      fogDetected: danger,
      lastSyncedAt: DateTime.now(),
      message: 'CNN server prediction received',
    ));
    if (lower.contains('pre')) {
      await sendCommand('ALERT_PRE_FOG');
    } else if (lower.contains('fog')) {
      await sendCommand('ALERT_FOG');
    }
  }

  Future<void> startSessionOnEsp32() async => sendCommand('START_SESSION');
  Future<void> stopSessionOnEsp32() async => sendCommand('STOP_SESSION');


  Future<void> setAlertMode(String modeCommand) async {
    await sendCommand('MODE:$modeCommand');
  }

  Future<void> setAutoSensorAlerts(bool enabled) async {
    await sendCommand('AUTO:${enabled ? 1 : 0}');
  }

  Future<void> testAlertMode() async {
    await sendCommand('TEST_ALL');
  }

  Future<void> stopAll() async {
    await setMotor1(0);
    await setMotor2(0);
    await setBuzzer(0);
    await sendCommand('STOP_ALL');
  }

  Future<void> requestSensorRead() async {
    await sendCommand('READ_SENSOR');
  }

  Future<void> acknowledgeAlert() async {
    await sendCommand('ACK');
  }

  Future<void> disconnect() async {
    await _inputSubscription?.cancel();
    _inputSubscription = null;

    try {
      await _connection?.finish();
    } catch (_) {}

    _connection = null;

    _handleDisconnected();
  }

  void _handleDisconnected() {
    _emit(
      _currentStatus.copyWith(
        isConnecting: false,
        isConnected: false,
        message: 'Disconnected',
      ),
    );
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  void dispose() {
    _inputSubscription?.cancel();
    _connection?.dispose();
    _statusController.close();
  }
}