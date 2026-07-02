import 'package:cloud_firestore/cloud_firestore.dart';

class FogAttackRecord {
  final String id;
  final String userId;
  final String source; // current أو manual
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;
  final String severity;
  final String notes;

  const FogAttackRecord({
    required this.id,
    required this.userId,
    required this.source,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.severity,
    this.notes = '',
  });

  FogAttackRecord copyWith({
    String? id,
    String? userId,
    String? source,
    DateTime? startTime,
    DateTime? endTime,
    Duration? duration,
    String? severity,
    String? notes,
  }) {
    return FogAttackRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      source: source ?? this.source,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      severity: severity ?? this.severity,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'source': source,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'durationSeconds': duration.inSeconds,
      'severity': severity,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory FogAttackRecord.fromFirestore(
    Map<String, dynamic> data,
    String documentId,
  ) {
    final Timestamp? startTimestamp = data['startTime'] as Timestamp?;
    final Timestamp? endTimestamp = data['endTime'] as Timestamp?;

    final DateTime start = startTimestamp?.toDate() ?? DateTime.now();
    final DateTime end = endTimestamp?.toDate() ?? start;

    return FogAttackRecord(
      id: data['id']?.toString() ?? documentId,
      userId: data['userId']?.toString() ?? '',
      source: data['source']?.toString() ?? 'manual',
      startTime: start,
      endTime: end,
      duration: Duration(
        seconds: data['durationSeconds'] is int
            ? data['durationSeconds'] as int
            : int.tryParse(data['durationSeconds']?.toString() ?? '0') ??
                end.difference(start).inSeconds,
      ),
      severity: data['severity']?.toString() ?? 'Mild',
      notes: data['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'source': source,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationSeconds': duration.inSeconds,
      'severity': severity,
      'notes': notes,
    };
  }

  factory FogAttackRecord.fromJson(Map<String, dynamic> json) {
    final DateTime start = DateTime.parse(json['startTime']);
    final DateTime end = DateTime.parse(json['endTime']);

    return FogAttackRecord(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      source: json['source'] ?? 'manual',
      startTime: start,
      endTime: end,
      duration: Duration(
        seconds: json['durationSeconds'] ?? end.difference(start).inSeconds,
      ),
      severity: json['severity'] ?? 'Mild',
      notes: json['notes'] ?? '',
    );
  }
}