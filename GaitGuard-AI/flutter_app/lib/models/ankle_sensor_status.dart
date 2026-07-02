class AnkleSensorStatus {
  final bool bluetoothOn;
  final bool isConnecting;
  final bool isConnected;
  final String deviceName;
  final String message;
  final int? motionValue;

  /// Internal name kept for compatibility with old code.
  /// User-facing UI now shows this as Freezing / Freezing prediction.
  final bool fogDetected;

  final int? batteryLevel;
  final DateTime? lastSyncedAt;
  final double? accX;
  final double? accY;
  final double? accZ;
  final double? gyroX;
  final double? gyroY;
  final double? gyroZ;
  final String prediction;
  final double probability;

  const AnkleSensorStatus({
    required this.bluetoothOn,
    required this.isConnecting,
    required this.isConnected,
    required this.deviceName,
    required this.message,
    required this.motionValue,
    required this.fogDetected,
    required this.batteryLevel,
    required this.lastSyncedAt,
    required this.accX,
    required this.accY,
    required this.accZ,
    required this.gyroX,
    required this.gyroY,
    required this.gyroZ,
    required this.prediction,
    required this.probability,
  });

  factory AnkleSensorStatus.initial() {
    return const AnkleSensorStatus(
      bluetoothOn: false,
      isConnecting: false,
      isConnected: false,
      deviceName: 'ESP32_FOG',
      message: 'Not connected',
      motionValue: null,
      fogDetected: false,
      batteryLevel: null,
      lastSyncedAt: null,
      accX: null,
      accY: null,
      accZ: null,
      gyroX: null,
      gyroY: null,
      gyroZ: null,
      prediction: 'Walking',
      probability: 0.0,
    );
  }

  AnkleSensorStatus copyWith({
    bool? bluetoothOn,
    bool? isConnecting,
    bool? isConnected,
    String? deviceName,
    String? message,
    int? motionValue,
    bool? fogDetected,
    int? batteryLevel,
    DateTime? lastSyncedAt,
    double? accX,
    double? accY,
    double? accZ,
    double? gyroX,
    double? gyroY,
    double? gyroZ,
    String? prediction,
    double? probability,
  }) {
    return AnkleSensorStatus(
      bluetoothOn: bluetoothOn ?? this.bluetoothOn,
      isConnecting: isConnecting ?? this.isConnecting,
      isConnected: isConnected ?? this.isConnected,
      deviceName: deviceName ?? this.deviceName,
      message: message ?? this.message,
      motionValue: motionValue ?? this.motionValue,
      fogDetected: fogDetected ?? this.fogDetected,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      accX: accX ?? this.accX,
      accY: accY ?? this.accY,
      accZ: accZ ?? this.accZ,
      gyroX: gyroX ?? this.gyroX,
      gyroY: gyroY ?? this.gyroY,
      gyroZ: gyroZ ?? this.gyroZ,
      prediction: prediction ?? this.prediction,
      probability: probability ?? this.probability,
    );
  }
}
