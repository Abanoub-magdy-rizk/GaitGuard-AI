import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/fog_attack_record.dart';

class LocalAttackService {
  static const String _attacksKey = 'gait_guard_attacks';

  Future<List<FogAttackRecord>> getAllAttacks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawAttacks = prefs.getString(_attacksKey);

    if (rawAttacks == null || rawAttacks.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(rawAttacks) as List<dynamic>;

    return decoded
        .map((item) => FogAttackRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<FogAttackRecord>> getUserAttacks(String userId) async {
    final attacks = await getAllAttacks();

    final userAttacks =
        attacks.where((attack) => attack.userId == userId).toList();

    userAttacks.sort((a, b) => b.startTime.compareTo(a.startTime));

    return userAttacks;
  }

  Future<void> saveAttack(FogAttackRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final attacks = await getAllAttacks();

    attacks.add(record);

    final String encoded = jsonEncode(
      attacks.map((attack) => attack.toJson()).toList(),
    );

    await prefs.setString(_attacksKey, encoded);
  }

  Future<List<FogAttackRecord>> getTodayAttacks(String userId) async {
    final attacks = await getUserAttacks(userId);
    final now = DateTime.now();

    return attacks.where((attack) {
      return attack.startTime.year == now.year &&
          attack.startTime.month == now.month &&
          attack.startTime.day == now.day;
    }).toList();
  }

  Future<List<FogAttackRecord>> getLastDaysAttacks({
    required String userId,
    required int days,
  }) async {
    final attacks = await getUserAttacks(userId);
    final from = DateTime.now().subtract(Duration(days: days));

    return attacks.where((attack) {
      return attack.startTime.isAfter(from);
    }).toList();
  }
}