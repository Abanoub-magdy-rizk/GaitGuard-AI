import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/fog_attack_record.dart';

class AttackingScreen extends StatefulWidget {
  const AttackingScreen({super.key});

  @override
  State<AttackingScreen> createState() => _AttackingScreenState();
}

class _AttackingScreenState extends State<AttackingScreen> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  DateTime? _startedAt;

  bool _isRunning = false;
  bool _isStopped = false;
  String _selectedSeverity = 'Mild';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
      _isStopped = false;
      _elapsed = Duration.zero;
      _startedAt = DateTime.now();
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsed += const Duration(seconds: 1);
      });
    });
  }

  void _stopTimer() {
    if (!_isRunning) return;

    _timer?.cancel();

    setState(() {
      _isRunning = false;
      _isStopped = true;

      if (_elapsed.inSeconds == 0) {
        _elapsed = const Duration(seconds: 1);
      }
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _saveAttack() {
    final DateTime endTime = DateTime.now();
    final DateTime startTime = _startedAt ?? endTime.subtract(_elapsed);

    final record = FogAttackRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: '',
      source: 'current',
      startTime: startTime,
      endTime: endTime,
      duration: _elapsed,
      severity: _selectedSeverity,
      notes: '',
    );

    Navigator.pop(context, record);
  }

  @override
  Widget build(BuildContext context) {
    if (_isStopped) {
      return _AttackRecordedView(
        durationText: _formatDuration(_elapsed),
        selectedSeverity: _selectedSeverity,
        onSeverityChanged: (value) {
          setState(() {
            _selectedSeverity = value;
          });
        },
        onSave: _saveAttack,
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            18 + MediaQuery.of(context).viewPadding.bottom,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 30,
                      color: Colors.black,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Track Freezing Attack',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                'Press Start when the attack begins, then\nStop when it ends.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.bodyGrey,
                  fontSize: 14,
                  height: 1.25,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 82),

              Text(
                _formatDuration(_elapsed),
                style: const TextStyle(
                  color: Color(0xFFF23B33),
                  fontSize: 38,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 92),

              if (!_isRunning)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _startTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Start',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: null,
                          style: ElevatedButton.styleFrom(
                            disabledBackgroundColor: Color(0xFFE8E8E8),
                            disabledForegroundColor: Color(0xFFA8AAAF),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Stop',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else ...[
                Container(
                  width: 112,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC4F1CD),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: const Text(
                    'Running',
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _stopTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF23B33),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Stop',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],

              const Spacer(),

              const _InfoBox(),

              const SizedBox(height: 42),

              Container(
                width: 134,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 21),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Color(0xFF3983E6),
            size: 34,
          ),
          SizedBox(width: 38),
          Expanded(
            child: Text(
              'Try to stand still or hold\nsupport if needed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 14,
                height: 1.25,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttackRecordedView extends StatelessWidget {
  final String durationText;
  final String selectedSeverity;
  final ValueChanged<String> onSeverityChanged;
  final VoidCallback onSave;

  const _AttackRecordedView({
    required this.durationText,
    required this.selectedSeverity,
    required this.onSeverityChanged,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            28,
            20,
            18 + MediaQuery.of(context).viewPadding.bottom,
          ),
          child: Column(
            children: [
              const Text(
                'Attack Recorded\nSuccessfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 28),

              const CircleAvatar(
                radius: 33,
                backgroundColor: AppColors.green,
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 42,
                ),
              ),

              const SizedBox(height: 35),

              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFDFD),
                  border: Border.all(
                    color: const Color(0xFFDADADA),
                    width: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      color: AppColors.bodyGrey,
                      size: 22,
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Duration',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      durationText,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 34),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'How severe was it?',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Container(
                height: 147,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFDFD),
                  border: Border.all(color: const Color(0xFFDADADA)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _SeverityRow(
                      title: 'Mild',
                      icon: Icons.sentiment_satisfied_alt,
                      color: AppColors.green,
                      selected: selectedSeverity == 'Mild',
                      onTap: () => onSeverityChanged('Mild'),
                    ),
                    const Divider(height: 1, color: Color(0xFFDADADA)),
                    _SeverityRow(
                      title: 'Moderate',
                      icon: Icons.sentiment_neutral,
                      color: Colors.orange,
                      selected: selectedSeverity == 'Moderate',
                      onTap: () => onSeverityChanged('Moderate'),
                    ),
                    const Divider(height: 1, color: Color(0xFFDADADA)),
                    _SeverityRow(
                      title: 'Severe',
                      icon: Icons.sentiment_dissatisfied,
                      color: AppColors.red,
                      selected: selectedSeverity == 'Severe',
                      onTap: () => onSeverityChanged('Severe'),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Attack',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 46),

              Container(
                width: 134,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeverityRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _SeverityRow({
    required this.title,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 19),
          child: Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              const SizedBox(width: 33),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (selected)
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F1F1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3386F3),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFDADADA)),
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