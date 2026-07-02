class SensorSample {
  final DateTime timestamp;
  final double accX;
  final double accY;
  final double accZ;
  final double gyroX;
  final double gyroY;
  final double gyroZ;
  final String prediction;
  final double probability;
  final String label;
  final String eventId;

  const SensorSample({
    required this.timestamp,
    required this.accX,
    required this.accY,
    required this.accZ,
    required this.gyroX,
    required this.gyroY,
    required this.gyroZ,
    this.prediction = 'Walking',
    this.probability = 0.0,
    this.label = '',
    this.eventId = '',
  });

  SensorSample copyWith({
    DateTime? timestamp,
    double? accX,
    double? accY,
    double? accZ,
    double? gyroX,
    double? gyroY,
    double? gyroZ,
    String? prediction,
    double? probability,
    String? label,
    String? eventId,
  }) {
    return SensorSample(
      timestamp: timestamp ?? this.timestamp,
      accX: accX ?? this.accX,
      accY: accY ?? this.accY,
      accZ: accZ ?? this.accZ,
      gyroX: gyroX ?? this.gyroX,
      gyroY: gyroY ?? this.gyroY,
      gyroZ: gyroZ ?? this.gyroZ,
      prediction: prediction ?? this.prediction,
      probability: probability ?? this.probability,
      label: label ?? this.label,
      eventId: eventId ?? this.eventId,
    );
  }

  String toCsvRow(String patientId, String sessionId) {
    String cell(Object? value) => '"${(value ?? '').toString().replaceAll('"', '""')}"';
    return [
      cell(patientId),
      cell(sessionId),
      cell(timestamp.toIso8601String()),
      accX.toStringAsFixed(6),
      accY.toStringAsFixed(6),
      accZ.toStringAsFixed(6),
      gyroX.toStringAsFixed(6),
      gyroY.toStringAsFixed(6),
      gyroZ.toStringAsFixed(6),
      cell(prediction),
      probability.toStringAsFixed(4),
      cell(label),
      cell(eventId),
    ].join(',');
  }
}
