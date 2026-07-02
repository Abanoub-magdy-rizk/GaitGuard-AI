import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_settings_service.dart';
import 'local_attack_service.dart';

class ServerApiService {
  ServerApiService._();

  static final ServerApiService instance = ServerApiService._();

  String get baseUrl => AppSettingsService.instance.serverUrl.value;

  Future<bool> pingServer() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 6));

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> uploadCsvText({
    required String csvText,
    required String filename,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/upload-dataset'),
    );

    request.files.add(
      http.MultipartFile.fromString(
        'file',
        csvText,
        filename: filename,
      ),
    );

    try {
      final response = await request.send().timeout(const Duration(seconds: 20));
      final body = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(body) as Map<String, dynamic>;
      }

      return <String, dynamic>{
        'ok': false,
        'message': body.isEmpty ? 'Upload failed' : body,
      };
    } catch (e) {
      return <String, dynamic>{
        'ok': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> uploadDataset({required String patientId}) async {
    final records = await LocalAttackService().getUserAttacks(patientId);

    if (records.isEmpty) {
      return <String, dynamic>{
        'ok': false,
        'message': 'No dataset yet',
      };
    }

    final csv = StringBuffer();
    csv.writeln(
      'patient_id,event_id,start_time,end_time,duration_seconds,severity,notes',
    );

    for (final record in records) {
      csv.writeln([
        _csv(patientId),
        _csv(record.id),
        _csv(record.startTime.toIso8601String()),
        _csv(record.endTime.toIso8601String()),
        record.duration.inSeconds,
        _csv(record.severity),
        _csv(record.notes),
      ].join(','));
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/upload-dataset'),
    );

    request.files.add(
      http.MultipartFile.fromString(
        'file',
        csv.toString(),
        filename: 'gait_guard_${patientId}_${DateTime.now().millisecondsSinceEpoch}.csv',
      ),
    );

    try {
      final response = await request.send().timeout(const Duration(seconds: 15));
      final body = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(body) as Map<String, dynamic>;
      }

      return <String, dynamic>{
        'ok': false,
        'message': body.isEmpty ? 'Upload failed' : body,
      };
    } catch (e) {
      return <String, dynamic>{
        'ok': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> predictCnnWindow(List<List<double>> window) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/predict-cnn'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'window': window}),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> predictCnnLive(List<List<double>> samples) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/predict-cnn-live'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'samples': samples}),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> trainCnn() async {
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/train-cnn'))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }


  Future<Map<String, dynamic>> trainCnnIncremental({
    double oldRatio = 0.70,
    double newRatio = 0.30,
    int maxWindows = 600,
    int epochs = 3,
    int batchSize = 32,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/train-cnn-incremental'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'old_ratio': oldRatio,
              'new_ratio': newRatio,
              'max_windows': maxWindows,
              'epochs': epochs,
              'batch_size': batchSize,
              'replace_strategy': 'new_replaces_old',
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getTrainingEvaluation() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/training-evaluation'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getAiDataAdvice() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/ai-data-advice'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }


  Future<Map<String, dynamic>> pendingTrainingDatasets() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/doctor/pending-training-data'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> approveTrainingDataset(String filename) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/doctor/approve-training-data'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'filename': filename}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getModelVersions() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/model-versions'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> rollbackModel(String version) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/rollback-model'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'version': version}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'ok': false, 'message': response.body};
    } catch (e) {
      return {'ok': false, 'message': e.toString()};
    }
  }

  String _csv(Object? value) {
    final text = (value ?? '').toString().replaceAll('"', '""');
    return '"$text"';
  }
}
