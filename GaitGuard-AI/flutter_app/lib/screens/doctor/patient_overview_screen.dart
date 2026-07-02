import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/fog_attack_record.dart';
import '../../services/firestore_attack_service.dart';
import '../../widgets/app_logo.dart';
import '../chat/chat_screen.dart';

class PatientOverviewScreen extends StatelessWidget {
  final AppUser doctor;
  final AppUser patient;

  const PatientOverviewScreen({
    super.key,
    required this.doctor,
    required this.patient,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground(context),
      body: SafeArea(
        child: StreamBuilder<List<FogAttackRecord>>(
          stream: FirestoreAttackService.instance.watchUserAttacks(patient.uid),
          builder: (context, snapshot) {
            final attacks = snapshot.data ?? [];
            final stats = _OverviewStats.fromAttacks(attacks);

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TopBar(
                    doctor: doctor,
                    patient: patient,
                    onBack: () => Navigator.pop(context),
                  ),

                  const SizedBox(height: 24),

                  _PatientHeaderCard(
                    patient: patient,
                    highRisk: stats.isHighRisk,
                  ),

                  const SizedBox(height: 18),

                  _RiskAlertCard(
                    highRisk: stats.isHighRisk,
                    lastAttackTime: stats.lastAttackTime,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Today’s Overview',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    height: 150,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _OverviewMetricCard(
                          icon: Icons.monitor_heart_outlined,
                          iconColor: Colors.blue,
                          title: 'Total Freezing',
                          subtitle: 'Attacks (30d)',
                          value: stats.total30d.toString(),
                          changeText: '↑ 20 %',
                          changeColor: AppColors.red,
                        ),
                        _OverviewMetricCard(
                          icon: Icons.calendar_month_outlined,
                          iconColor: Colors.blue,
                          title: 'Last Attack',
                          subtitle: stats.lastAttackDateLabel,
                          value: stats.lastAttackTime,
                          changeText: '',
                          changeColor: Colors.transparent,
                        ),
                        _OverviewMetricCard(
                          icon: Icons.access_time,
                          iconColor: const Color(0xFFF3922D),
                          title: 'High Risk',
                          subtitle: 'Episodes (30d)',
                          value: stats.highRiskEpisodes30d.toString(),
                          changeText: '↑ 33%',
                          changeColor: AppColors.red,
                        ),
                        _OverviewMetricCard(
                          icon: Icons.warning_amber_outlined,
                          iconColor: AppColors.green,
                          title: 'Avg Freezing',
                          subtitle: 'Duration (30d)',
                          value: '${stats.avgFogDurationMinutes30d} min',
                          changeText: '↑ 10%',
                          changeColor: AppColors.green,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Live Monitoring',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    height: 132,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: const [
                        _LiveMonitoringCard(
                          title: 'Tremor',
                          value: '6.2',
                          suffix: '/10',
                          waveColor: AppColors.red,
                        ),
                        _LiveMonitoringCard(
                          title: 'Gait Stability',
                          value: '82',
                          suffix: '%',
                          waveColor: AppColors.green,
                        ),
                        _LiveMonitoringCard(
                          title: 'Step Frequency',
                          value: '78',
                          suffix: ' step/min',
                          waveColor: AppColors.green,
                        ),
                        _LiveMonitoringCard(
                          title: 'Freezing Risk',
                          value: '78',
                          suffix: '%',
                          waveColor: AppColors.red,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Recent Alerts',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 14),

                  _RecentAlertsList(
                    attacks: attacks,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final AppUser doctor;
  final AppUser patient;
  final VoidCallback onBack;

  const _TopBar({
    required this.doctor,
    required this.patient,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const Icon(
            Icons.arrow_back,
            size: 32,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 22),
        const AppLogo(
          width: 128,
          height: 58,
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Chat',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  currentUserId: doctor.uid,
                  currentUserName: doctor.name.isEmpty ? 'Doctor' : doctor.name,
                  otherUserId: patient.uid,
                  otherUserName: patient.name.isEmpty ? 'Patient' : patient.name,
                  title: 'Patient Chat',
                ),
              ),
            );
          },
          icon: const Icon(Icons.chat_bubble_outline, color: AppColors.primaryBlue, size: 28),
        ),
        _Avatar(
          user: doctor,
          radius: 28,
          icon: Icons.local_hospital_outlined,
        ),
      ],
    );
  }
}

class _PatientHeaderCard extends StatelessWidget {
  final AppUser patient;
  final bool highRisk;

  const _PatientHeaderCard({
    required this.patient,
    required this.highRisk,
  });

  @override
  Widget build(BuildContext context) {
    final patientCode = patient.patientCode.isEmpty
        ? '#PT-${patient.uid.substring(0, 5).toUpperCase()}'
        : patient.patientCode;

    final diagnosis =
        patient.diagnosis.isEmpty ? 'PD - Stage 3' : patient.diagnosis;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _Avatar(
            user: patient,
            radius: 40,
            icon: Icons.person,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        patient.name.isEmpty ? 'Patient' : patient.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: highRisk
                            ? const Color(0xFFFFC3C0)
                            : const Color(0xFFC2ECC8),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        highRisk ? 'High Risk' : 'Stable',
                        style: TextStyle(
                          color: highRisk ? AppColors.red : AppColors.green,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'ID: $patientCode    Age: ${patient.age}     ${patient.gender}',
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Diagnosis: ',
                        style: TextStyle(color: AppColors.bodyGrey),
                      ),
                      TextSpan(
                        text: diagnosis,
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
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

class _RiskAlertCard extends StatelessWidget {
  final bool highRisk;
  final String lastAttackTime;

  const _RiskAlertCard({
    required this.highRisk,
    required this.lastAttackTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: highRisk ? const Color(0xFFFFE8E8) : const Color(0xFFE7F7EA),
        border: Border.all(
          color: highRisk ? const Color(0xFFFFB8B8) : const Color(0xFFC2ECC8),
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            highRisk ? Icons.warning_rounded : Icons.check_circle,
            color: highRisk ? AppColors.red : AppColors.green,
            size: 54,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highRisk ? 'Freezing Risk Detected' : 'Patient is Stable',
                  style: TextStyle(
                    color: highRisk ? AppColors.red : AppColors.green,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  highRisk
                      ? 'High probability of freezing in the next 30 min'
                      : 'No high risk pattern detected right now',
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  lastAttackTime,
                  style: TextStyle(
                    color: highRisk ? AppColors.red : AppColors.green,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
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

class _OverviewMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String value;
  final String changeText;
  final Color changeColor;

  const _OverviewMetricCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.changeText,
    required this.changeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 26,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.bodyGrey,
              fontSize: 11,
              height: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (changeText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              changeText,
              style: TextStyle(
                color: changeColor,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LiveMonitoringCard extends StatelessWidget {
  final String title;
  final String value;
  final String suffix;
  final Color waveColor;

  const _LiveMonitoringCard({
    required this.title,
    required this.value,
    required this.suffix,
    required this.waveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 138,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: suffix,
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          CustomPaint(
            size: const Size(88, 18),
            painter: _MiniWavePainter(color: waveColor),
          ),
        ],
      ),
    );
  }
}

class _RecentAlertsList extends StatelessWidget {
  final List<FogAttackRecord> attacks;

  const _RecentAlertsList({
    required this.attacks,
  });

  @override
  Widget build(BuildContext context) {
    if (attacks.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.borderGrey),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'No recent alerts yet.',
          style: TextStyle(
            color: AppColors.bodyGrey,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final recent = attacks.take(3).toList();

    return Column(
      children: recent.map((attack) {
        return _AlertRow(
          title: attack.source == 'current'
              ? 'FoG Detected'
              : 'Manual FoG Logged',
          timeText: 'Today at ${_OverviewStats.formatTime(attack.startTime)}',
          status: attack.source == 'current' ? 'Confirmed' : 'Logged',
          color: attack.severity == 'Severe'
              ? AppColors.red
              : const Color(0xFFF3922D),
        );
      }).toList(),
    );
  }
}

class _AlertRow extends StatelessWidget {
  final String title;
  final String timeText;
  final String status;
  final Color color;

  const _AlertRow({
    required this.title,
    required this.timeText,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 0),
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: color,
            size: 34,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  timeText,
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.18),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewStats {
  final int total30d;
  final int highRiskEpisodes30d;
  final int avgFogDurationMinutes30d;
  final String lastAttackTime;
  final String lastAttackDateLabel;
  final bool isHighRisk;

  const _OverviewStats({
    required this.total30d,
    required this.highRiskEpisodes30d,
    required this.avgFogDurationMinutes30d,
    required this.lastAttackTime,
    required this.lastAttackDateLabel,
    required this.isHighRisk,
  });

  factory _OverviewStats.fromAttacks(List<FogAttackRecord> attacks) {
    final now = DateTime.now();

    final last30Days = attacks.where((attack) {
      return attack.startTime.isAfter(now.subtract(const Duration(days: 30)));
    }).toList();

    final highRisk = last30Days.where((attack) {
      return attack.severity == 'Severe';
    }).length;

    int avgDuration = 0;

    if (last30Days.isNotEmpty) {
      final totalSeconds = last30Days.fold<int>(
        0,
        (sum, attack) => sum + attack.duration.inSeconds,
      );

      avgDuration = (totalSeconds / last30Days.length / 60).round();
    }

    final lastAttack = attacks.isEmpty ? null : attacks.first;

    final bool isHighRisk = highRisk >= 1 || last30Days.length >= 3;

    return _OverviewStats(
      total30d: last30Days.length,
      highRiskEpisodes30d: highRisk,
      avgFogDurationMinutes30d: avgDuration,
      lastAttackTime: lastAttack == null ? '--' : formatTime(lastAttack.startTime),
      lastAttackDateLabel: lastAttack == null ? '--' : 'Today, ${formatTime(lastAttack.startTime)}',
      isHighRisk: isHighRisk,
    );
  }

  static String formatTime(DateTime date) {
    final hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;

    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }
}

class _Avatar extends StatelessWidget {
  final AppUser user;
  final double radius;
  final IconData icon;

  const _Avatar({
    required this.user,
    required this.radius,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    if (user.imagePath.isNotEmpty) {
      return ClipOval(
        child: Image.asset(
          user.imagePath,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _fallback();
          },
        ),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    final initial =
        user.name.trim().isEmpty ? '?' : user.name.trim()[0].toUpperCase();

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFEAF3FF),
      child: Text(
        initial,
        style: TextStyle(
          color: AppColors.primaryBlue,
          fontSize: radius * 0.72,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _MiniWavePainter extends CustomPainter {
  final Color color;

  const _MiniWavePainter({
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    path.moveTo(0, size.height / 2);

    for (double x = 0; x <= size.width; x += 4) {
      final y = size.height / 2 + 5 * (x % 16 < 8 ? 1 : -1);
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MiniWavePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}