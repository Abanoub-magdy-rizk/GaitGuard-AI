import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/fog_attack_record.dart';

class TrendsScreen extends StatelessWidget {
  final double riskValue;
  final List<FogAttackRecord> attacks;

  const TrendsScreen({
    super.key,
    required this.riskValue,
    required this.attacks,
  });

  double get _safeRiskValue {
    return riskValue.clamp(0.0, 1.0);
  }

  int get _percentage {
    return (_safeRiskValue * 100).round();
  }

  String get _riskLabel {
    if (_safeRiskValue < 0.40) return 'Low';
    if (_safeRiskValue < 0.70) return 'Moderate';
    return 'High';
  }

  Color get _riskColor {
    if (_safeRiskValue < 0.40) return AppColors.green;
    if (_safeRiskValue < 0.70) return const Color(0xFFF3922D);
    return AppColors.red;
  }

  Color get _riskBadgeColor {
    if (_safeRiskValue < 0.40) return const Color(0xFFC2ECC8);
    if (_safeRiskValue < 0.70) return const Color(0xFFFFE4C7);
    return const Color(0xFFFFC3C0);
  }

  String get _highRiskWindowText {
    if (attacks.isEmpty) {
      return 'Not enough data yet';
    }

    final Map<int, int> bins = {
      0: 0,
      3: 0,
      6: 0,
      9: 0,
      12: 0,
      15: 0,
      18: 0,
      21: 0,
    };

    for (final attack in attacks) {
      final int hour = attack.startTime.hour;
      final int binStart = (hour ~/ 3) * 3;
      bins[binStart] = (bins[binStart] ?? 0) + 1;
    }

    int bestStart = 0;
    int bestCount = -1;

    bins.forEach((start, count) {
      if (count > bestCount) {
        bestStart = start;
        bestCount = count;
      }
    });

    if (bestCount <= 0) {
      return 'Not enough data yet';
    }

    final int end = (bestStart + 3) % 24;

    return '${_formatHour(bestStart)} - ${_formatHour(end)}';
  }

  String get _mainReason {
    if (attacks.isEmpty) {
      return 'More records will improve prediction accuracy';
    }

    final eveningAttacks = attacks.where((attack) {
      final hour = attack.startTime.hour;
      return hour >= 16 && hour < 21;
    }).length;

    if (eveningAttacks >= (attacks.length / 2)) {
      return 'Most Episodes Occur in the evening for you';
    }

    return 'Recent attacks increased your current risk score';
  }

  String get _fatigueReason {
    if (_safeRiskValue >= 0.70) {
      return 'Risk level is higher lately';
    }

    if (_safeRiskValue >= 0.40) {
      return 'Fatigue level may be higher lately';
    }

    return 'Current risk is low based on recent records';
  }

  String get _similarDaysReason {
    if (attacks.length < 2) {
      return 'More episodes on similar days will improve prediction';
    }

    final todayWeekday = DateTime.now().weekday;
    final similarDayCount = attacks.where((attack) {
      return attack.startTime.weekday == todayWeekday;
    }).length;

    if (similarDayCount >= 2) {
      return 'More Episodes on similar days in the past';
    }

    return 'Recent history is being used for prediction';
  }

  String _formatHour(int hour24) {
    final int normalized = hour24 % 24;
    final int hour12 = normalized == 0
        ? 12
        : normalized > 12
            ? normalized - 12
            : normalized;

    final String period = normalized >= 12 ? 'PM' : 'AM';

    return '$hour12:00 $period';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 170),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _TrendsHeader(),

            const SizedBox(height: 24),

            _RiskLevelCard(
              riskValue: _safeRiskValue,
              percentage: _percentage,
              riskLabel: _riskLabel,
              riskColor: _riskColor,
              riskBadgeColor: _riskBadgeColor,
              windowText: _highRiskWindowText,
            ),

            const SizedBox(height: 22),

            _WhyPredictionCard(
              mainReason: _mainReason,
              fatigueReason: _fatigueReason,
              similarDaysReason: _similarDaysReason,
            ),

            const SizedBox(height: 22),

            _HighRiskWindowCard(
              windowText: _highRiskWindowText,
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendsHeader extends StatelessWidget {
  const _TrendsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {},
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const Icon(
            Icons.arrow_back,
            size: 30,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 14),
        const Text(
          'Your Risk Prediction',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _RiskLevelCard extends StatelessWidget {
  final double riskValue;
  final int percentage;
  final String riskLabel;
  final Color riskColor;
  final Color riskBadgeColor;
  final String windowText;

  const _RiskLevelCard({
    required this.riskValue,
    required this.percentage,
    required this.riskLabel,
    required this.riskColor,
    required this.riskBadgeColor,
    required this.windowText,
  });

  @override
  Widget build(BuildContext context) {
    final String subtitle = windowText == 'Not enough data yet'
        ? 'Probability of FoG based on recent records'
        : 'Probability of FoG during\n$windowText';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.09),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Risk Level',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: riskBadgeColor,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  riskLabel,
                  style: TextStyle(
                    color: riskColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 56),

          SizedBox(
            width: 190,
            height: 130,
            child: CustomPaint(
              painter: _RiskGaugePainter(
                value: riskValue,
                color: riskColor,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$percentage%',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 34),

          Text(
            subtitle,
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: AppColors.bodyGrey,
              fontSize: 20,
              height: 1.15,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _RiskGaugePainter extends CustomPainter {
  final double value;
  final Color color;

  const _RiskGaugePainter({
    required this.value,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = 16;
    final Offset center = Offset(size.width / 2, size.height * 0.88);
    final double radius = size.width * 0.42;

    final Rect arcRect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    final Paint backgroundPaint = Paint()
      ..color = const Color(0xFFF8EFE2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final Paint foregroundPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const double startAngle = math.pi;
    const double sweepAngle = math.pi;

    canvas.drawArc(
      arcRect,
      startAngle,
      sweepAngle,
      false,
      backgroundPaint,
    );

    canvas.drawArc(
      arcRect,
      startAngle,
      sweepAngle * value,
      false,
      foregroundPaint,
    );

    final Paint tickPaint = Paint()
      ..color = const Color(0xFFDADADA)
      ..strokeWidth = 1;

    for (int i = 0; i <= 10; i++) {
      final double angle = math.pi + (math.pi * i / 10);
      final Offset start = Offset(
        center.dx + math.cos(angle) * (radius - 18),
        center.dy + math.sin(angle) * (radius - 18),
      );
      final Offset end = Offset(
        center.dx + math.cos(angle) * (radius - 8),
        center.dy + math.sin(angle) * (radius - 8),
      );

      canvas.drawLine(start, end, tickPaint);
    }

    final double needleAngle = math.pi + (math.pi * value);

    final Offset needleEnd = Offset(
      center.dx + math.cos(needleAngle) * (radius - 24),
      center.dy + math.sin(needleAngle) * (radius - 24),
    );

    final Paint needlePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color,
          color.withOpacity(0.05),
        ],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ).createShader(
        Rect.fromPoints(center, needleEnd),
      )
      ..style = PaintingStyle.fill;

    final Path needlePath = Path()
      ..moveTo(center.dx - 6, center.dy)
      ..lineTo(center.dx + 6, center.dy)
      ..lineTo(needleEnd.dx, needleEnd.dy)
      ..close();

    canvas.drawPath(needlePath, needlePaint);

    final Paint centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Paint centerBorderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;

    canvas.drawCircle(center, 13, centerPaint);
    canvas.drawCircle(center, 13, centerBorderPaint);
  }

  @override
  bool shouldRepaint(covariant _RiskGaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.color != color;
  }
}

class _WhyPredictionCard extends StatelessWidget {
  final String mainReason;
  final String fatigueReason;
  final String similarDaysReason;

  const _WhyPredictionCard({
    required this.mainReason,
    required this.fatigueReason,
    required this.similarDaysReason,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Why this Prediction?',
            style: TextStyle(
              color: Colors.black,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 34),

          _ReasonRow(
            icon: Icons.timer_outlined,
            text: mainReason,
          ),

          const SizedBox(height: 28),

          _ReasonRow(
            icon: Icons.battery_4_bar_outlined,
            text: fatigueReason,
          ),

          const SizedBox(height: 28),

          _ReasonRow(
            icon: Icons.bar_chart_outlined,
            text: similarDaysReason,
          ),
        ],
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ReasonRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 34,
        ),
        const SizedBox(width: 32),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              height: 1.18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _HighRiskWindowCard extends StatelessWidget {
  final String windowText;

  const _HighRiskWindowCard({
    required this.windowText,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasEnoughData = windowText != 'Not enough data yet';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.red,
            size: 34,
          ),

          const SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'High Risk Windows',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 26),

                Text(
                  windowText,
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  hasEnoughData
                      ? 'Be extra careful during this time'
                      : 'Record more attacks to improve this prediction',
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 18,
                    height: 1.25,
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