import 'package:flutter/material.dart';
import '../../core/app_assets.dart';
import '../../models/ankle_sensor_status.dart';
import '../../services/esp32_bluetooth_service.dart';

import '../../core/app_colors.dart';
import '../../models/fog_attack_record.dart';
import '../../widgets/app_logo.dart';
import 'attacking_screen.dart';
import 'log_attack_screen.dart';
import 'live_walking_monitor_screen.dart';

class PatientHomeScreen extends StatelessWidget {
  final String userId;
  final String userName;
  final int attacksToday;
  final double riskValue;
  final String lastAttack;
  final FogAttackRecord? recentAttack;
  final ValueChanged<FogAttackRecord> onAttackSaved;
  final VoidCallback onAttackDenied;

  const PatientHomeScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.attacksToday,
    required this.riskValue,
    required this.lastAttack,
    required this.recentAttack,
    required this.onAttackSaved,
    required this.onAttackDenied,
  });

  String get greetingText {
    final int hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }

  String get riskLabel {
    if (riskValue < 0.45) return 'Low';
    if (riskValue < 0.75) return 'Moderate';
    return 'High';
  }

  Color get riskColor {
    if (riskValue < 0.45) return AppColors.green;
    if (riskValue < 0.75) return Colors.orange;
    return Colors.red;
  }

  Color get riskBadgeColor {
    if (riskValue < 0.45) return AppColors.lowGreen;
    if (riskValue < 0.75) return const Color(0xFFFFE2B8);
    return AppColors.lightRed;
  }

  Future<void> _openAttackBottomSheet(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.pageBackground(context),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(32),
        ),
      ),
      builder: (context) {
        return AttackConfirmationBottomSheet(
          onYes: () async {
            Navigator.pop(context);

            final FogAttackRecord? record =
                await Navigator.push<FogAttackRecord>(
              context,
              MaterialPageRoute(
                builder: (context) => const AttackingScreen(),
              ),
            );

            if (record != null) {
              onAttackSaved(
                record.copyWith(
                  userId: userId,
                  source: 'current',
                ),
              );
            }
          },
          onNo: () {
            Navigator.pop(context);
            onAttackDenied();
          },
        );
      },
    );
  }

  Future<void> _openManualLogAttack(BuildContext context) async {
    final FogAttackRecord? record = await Navigator.push<FogAttackRecord>(
      context,
      MaterialPageRoute(
        builder: (context) => LogAttackScreen(
          userId: userId,
        ),
      ),
    );

    if (record != null) {
      onAttackSaved(record);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          20,
          22,
          20,
          140 + MediaQuery.of(context).viewPadding.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _PatientHeader(),

            const SizedBox(height: 16),

            Text(
              '$greetingText,\n$userName!',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "You're doing well today",
              style: TextStyle(
                color: AppColors.bodyGrey,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),

            const SizedBox(height: 18),

            if (recentAttack != null) ...[
              _RecentAttackCard(record: recentAttack!),
              const SizedBox(height: 14),
            ],

            _StatusCard(
              riskValue: riskValue,
            ),

            const SizedBox(height: 14),

            StreamBuilder<AnkleSensorStatus>(
  stream: Esp32BluetoothService.instance.statusStream,
  initialData: Esp32BluetoothService.instance.currentStatus,
  builder: (context, snapshot) {
    final status = snapshot.data ?? AnkleSensorStatus.initial();

    return _SensorCard(
      status: status,
      onReconnect: () {
        Esp32BluetoothService.instance.connectToEsp32();
      },
    );
  },
),

            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LiveWalkingMonitorScreen(patientId: userId),
                    ),
                  );
                },
                icon: const Icon(Icons.monitor_heart_outlined),
                label: const Text(
                  'Open Live Walking Monitor',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),

            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => _openAttackBottomSheet(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Did a freezing attack happen?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            _RiskLevelCard(
              riskValue: riskValue,
              riskLabel: riskLabel,
              riskColor: riskColor,
              riskBadgeColor: riskBadgeColor,
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _SmallInfoCard(
                    icon: Icons.accessibility_new,
                    title: 'Attacks Today',
                    value: '$attacksToday',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SmallInfoCard(
                    icon: Icons.schedule,
                    title: 'Last Attack',
                    value: lastAttack,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _LogFogAttackCard(
              onTap: () => _openManualLogAttack(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientHeader extends StatelessWidget {
  const _PatientHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const AppLogo(
          width: 122,
          height: 63,
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.notifications_none,
            size: 28,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  final double riskValue;

  const _StatusCard({
    required this.riskValue,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOkay = riskValue < 0.75;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isOkay ? AppColors.lightGreen : AppColors.lightRed,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: isOkay ? AppColors.green : AppColors.red,
            child: Icon(
              isOkay ? Icons.check : Icons.warning_amber_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOkay ? "You're doing well" : 'High risk detected',
                  style: TextStyle(
                    color: isOkay ? AppColors.green : AppColors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isOkay
                      ? 'No freezing Detected\nKeep up the good movement!'
                      : 'Please stay steady\nand follow safety tips.',
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 13,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final AnkleSensorStatus status;
  final VoidCallback onReconnect;

  const _SensorCard({
    required this.status,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    final bool isConnected = status.isConnected;

    return InkWell(
      onTap: onReconnect,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.borderGrey),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Opacity(
              opacity: isConnected ? 1 : 0.35,
              child: Image.asset(
                AppAssets.bluetooth,
                width: 44,
                height: 44,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.deviceName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    status.message,
                    style: TextStyle(
                      color: isConnected ? AppColors.green : AppColors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  status.fogDetected ? 'FREEZING' : 'OK',
                  style: TextStyle(
                    color: status.fogDetected ? Colors.red : AppColors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  status.motionValue == null ? 'M: --' : 'M: ${status.motionValue}',
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskLevelCard extends StatelessWidget {
  final double riskValue;
  final String riskLabel;
  final Color riskColor;
  final Color riskBadgeColor;

  const _RiskLevelCard({
    required this.riskValue,
    required this.riskLabel,
    required this.riskColor,
    required this.riskBadgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 118,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Risk Level Today',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: riskBadgeColor,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  riskLabel,
                  style: TextStyle(
                    color: riskColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: riskValue,
              minHeight: 12,
              color: riskColor,
              backgroundColor: const Color(0xFFE1E1E1),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Low',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
              Text(
                'High',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _SmallInfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 124,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFF4F7FA),
            child: Icon(
              icon,
              color: Colors.black,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentAttackCard extends StatelessWidget {
  final FogAttackRecord record;

  const _RecentAttackCard({
    required this.record,
  });

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _formatTime(DateTime dateTime) {
    final int hour = dateTime.hour == 0
        ? 12
        : dateTime.hour > 12
            ? dateTime.hour - 12
            : dateTime.hour;

    final String minute = dateTime.minute.toString().padLeft(2, '0');
    final String period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE1BD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD6A6)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check,
            color: Color(0xFFF3922D),
            size: 44,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent attack Recorded',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Today, ${_formatTime(record.startTime)}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Duration ${_formatDuration(record.duration)}',
                  style: const TextStyle(
                    color: Color(0xFFF3922D),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogFogAttackCard extends StatelessWidget {
  final VoidCallback onTap;

  const _LogFogAttackCard({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Row(
            children: [
              Container(
                width: 96,
                height: 92,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFDADA),
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(18),
                  ),
                ),
                child: const Icon(
                  Icons.emergency_share,
                  color: Color(0xFFF93535),
                  size: 48,
                ),
              ),
              Expanded(
                child: Container(
                  height: 92,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF93535),
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Log FoG Attack',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AttackConfirmationBottomSheet extends StatelessWidget {
  final VoidCallback onYes;
  final VoidCallback onNo;

  const AttackConfirmationBottomSheet({
    super.key,
    required this.onYes,
    required this.onNo,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * 0.64,
          ),
          padding: const EdgeInsets.fromLTRB(20, 17, 19, 22),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(32),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8DBE6),
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Did a freezing attack\nhappen now?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 28,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Please confirm so we can record\nthe attack accurately.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.bodyGrey,
                  fontSize: 18,
                  height: 1.4,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 38),
              _BottomSheetButton(
                title: 'Yes, it happened',
                onPressed: onYes,
              ),
              const SizedBox(height: 16),
              _BottomSheetButton(
                title: 'No, I’m okay',
                onPressed: onNo,
              ),
              const SizedBox(height: 36),
              Image.asset(
                'assets/images/elderly_attack.png',
                width: 180,
                height: 202,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    width: 180,
                    height: 160,
                    child: Icon(
                      Icons.elderly,
                      size: 110,
                      color: AppColors.bodyGrey,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomSheetButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const _BottomSheetButton({
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFF6F6F6),
          side: const BorderSide(
            color: Color(0xFFDADADA),
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }
}