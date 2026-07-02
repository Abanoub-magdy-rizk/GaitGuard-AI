import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/firebase_auth_service.dart';
import '../../models/app_user.dart';
import '../../models/fog_attack_record.dart';
import '../../services/esp32_bluetooth_service.dart';
import '../../services/firestore_attack_service.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'history_screen.dart';
import 'patient_home_screen.dart';
import 'profile_screen.dart';
import 'trends_screen.dart';

class PatientMainScreen extends StatefulWidget {
  static const String routeName = '/patient-main';

  final AppUser user;

  const PatientMainScreen({
    super.key,
    required this.user,
  });

  @override
  State<PatientMainScreen> createState() => _PatientMainScreenState();
}

class _PatientMainScreenState extends State<PatientMainScreen> {
  int _currentIndex = 0;
  late AppUser _user;

  StreamSubscription<List<FogAttackRecord>>? _attacksSubscription;

  List<FogAttackRecord> _attacks = [];
  FogAttackRecord? _recentAttack;

  int _attacksToday = 0;
  int _totalFog30d = 0;
  int _highRiskEpisodes30d = 0;
  int _avgFogDurationMinutes30d = 0;

  double _riskValue = 0.20;
  String _lastAttack = '--';

  @override
  void initState() {
    super.initState();

    _user = widget.user;

    _listenToUserAttacks();

    Esp32BluetoothService.instance.initialize();
  }

  @override
  void dispose() {
    _attacksSubscription?.cancel();
    super.dispose();
  }

  void _listenToUserAttacks() {
    _attacksSubscription?.cancel();

    _attacksSubscription =
        FirestoreAttackService.instance.watchUserAttacks(_user.uid).listen(
      (attacks) {
        if (!mounted) return;

        setState(() {
          _attacks = attacks;
          _recalculateStats();
        });
      },
onError: (error) {
  final message = error.toString();

  final bool userLoggedOut =
      FirebaseAuthService.instance.currentUser == null;

  if (userLoggedOut && message.contains('permission-denied')) {
    return;
  }

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message.replaceAll('Exception: ', ''),
      ),
    ),
  );
},
    );
  }

  void _recalculateStats() {
    final now = DateTime.now();

    final todayAttacks = _attacks.where((attack) {
      return attack.startTime.year == now.year &&
          attack.startTime.month == now.month &&
          attack.startTime.day == now.day;
    }).toList();

    final last30Days = _attacks.where((attack) {
      return attack.startTime.isAfter(
        now.subtract(const Duration(days: 30)),
      );
    }).toList();

    _attacksToday = todayAttacks.length;
    _totalFog30d = last30Days.length;
    _recentAttack = _attacks.isEmpty ? null : _attacks.first;

    if (_recentAttack == null) {
      _lastAttack = '--';
    } else {
      final minutes = _recentAttack!.duration.inMinutes
          .remainder(60)
          .toString()
          .padLeft(2, '0');

      final seconds = _recentAttack!.duration.inSeconds
          .remainder(60)
          .toString()
          .padLeft(2, '0');

      _lastAttack = '$minutes:$seconds';
    }

    _highRiskEpisodes30d = last30Days.where((attack) {
      return attack.severity == 'Severe';
    }).length;

    if (last30Days.isEmpty) {
      _avgFogDurationMinutes30d = 0;
    } else {
      final totalSeconds = last30Days.fold<int>(
        0,
        (sum, attack) => sum + attack.duration.inSeconds,
      );

      _avgFogDurationMinutes30d =
          (totalSeconds / last30Days.length / 60).round();
    }

    final todayScore = _attacksToday * 0.18;
    final severeScore = _highRiskEpisodes30d * 0.07;
    final frequencyScore = _totalFog30d * 0.015;

    _riskValue =
        (0.20 + todayScore + severeScore + frequencyScore).clamp(0.0, 1.0);
  }

  Future<void> _saveAttackRecord(FogAttackRecord record) async {
    final fixedRecord = record.copyWith(
      userId: _user.uid,
      id: record.id.isEmpty
          ? DateTime.now().millisecondsSinceEpoch.toString()
          : record.id,
    );

    await FirestoreAttackService.instance.saveAttack(fixedRecord);
  }

  void _markOkay() {
    setState(() {
      _riskValue = (_riskValue - 0.05).clamp(0.0, 1.0);
    });
  }

  void _updateUser(AppUser updatedUser) {
    setState(() {
      _user = updatedUser;
    });
  }

  void _openHistoryTab() {
    setState(() {
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      PatientHomeScreen(
        userId: _user.uid,
        userName: _user.name,
        attacksToday: _attacksToday,
        riskValue: _riskValue,
        lastAttack: _lastAttack,
        recentAttack: _recentAttack,
        onAttackSaved: _saveAttackRecord,
        onAttackDenied: _markOkay,
      ),
      HistoryScreen(
        attacks: _attacks,
      ),
      TrendsScreen(
        riskValue: _riskValue,
        attacks: _attacks,
      ),
      ProfileScreen(
        user: _user,
        totalFog30d: _totalFog30d,
        lastAttack: _lastAttack,
        highRiskEpisodes30d: _highRiskEpisodes30d,
        avgFogDurationMinutes30d: _avgFogDurationMinutes30d,
        onUserUpdated: _updateUser,
        onOpenHistory: _openHistoryTab,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.pageBackground(context),
      body: Stack(
        children: [
          Positioned.fill(
            child: pages[_currentIndex],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppBottomNavBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}