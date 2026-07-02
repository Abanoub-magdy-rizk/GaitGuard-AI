import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/fog_attack_record.dart';

class LogAttackScreen extends StatefulWidget {
  final String userId;

  const LogAttackScreen({
    super.key,
    required this.userId,
  });

  @override
  State<LogAttackScreen> createState() => _LogAttackScreenState();
}

class _LogAttackScreenState extends State<LogAttackScreen> {
  String _selectedSeverity = 'Mild';
  final TextEditingController _notesController = TextEditingController();

  late DateTime _attackTime;

  @override
  void initState() {
    super.initState();
    _attackTime = DateTime.now();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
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

  Future<void> _pickAttackTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_attackTime),
    );

    if (picked == null) return;

    final now = DateTime.now();

    setState(() {
      _attackTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _saveEntry() async {
    final record = FogAttackRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: widget.userId,
      source: 'manual',
      startTime: _attackTime,
      endTime: _attackTime.add(const Duration(minutes: 1)),
      duration: const Duration(minutes: 1),
      severity: _selectedSeverity,
      notes: _notesController.text.trim(),
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(32),
        ),
      ),
      builder: (context) {
        return _LogSuccessBottomSheet(
          onGoHome: () {
            Navigator.pop(context);
            Navigator.pop(context, record);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            20,
            26,
            20,
            120 + bottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                  const SizedBox(width: 15),
                  const Text(
                    'Log Attack',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 42),

              const Text(
                'Time of Attack',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 22),

              InkWell(
                onTap: _pickAttackTime,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        size: 26,
                      ),
                      const SizedBox(width: 46),
                      Text(
                        _formatTime(_attackTime),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Severity',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 27),

              Container(
                height: 147,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFDFD),
                  border: Border.all(color: const Color(0xFFDADADA)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _SeverityOption(
                      title: 'Mild',
                      icon: Icons.sentiment_satisfied_alt,
                      color: AppColors.green,
                      selected: _selectedSeverity == 'Mild',
                      onTap: () => setState(() => _selectedSeverity = 'Mild'),
                    ),
                    const Divider(height: 1, color: Color(0xFFDADADA)),
                    _SeverityOption(
                      title: 'Moderate',
                      icon: Icons.sentiment_neutral,
                      color: Colors.orange,
                      selected: _selectedSeverity == 'Moderate',
                      onTap: () {
                        setState(() => _selectedSeverity = 'Moderate');
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFDADADA)),
                    _SeverityOption(
                      title: 'Severe',
                      icon: Icons.sentiment_dissatisfied,
                      color: AppColors.red,
                      selected: _selectedSeverity == 'Severe',
                      onTap: () => setState(() => _selectedSeverity = 'Severe'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Notes (Optional)',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 23),

              TextField(
                controller: _notesController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Add any additional details......',
                  hintStyle: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 12,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFDFDFD),
                  contentPadding: const EdgeInsets.fromLTRB(23, 14, 23, 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFDADADA)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primaryBlue),
                  ),
                ),
              ),

              const SizedBox(height: 52),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveEntry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Entry',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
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

class _SeverityOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _SeverityOption({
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

class _LogSuccessBottomSheet extends StatelessWidget {
  final VoidCallback onGoHome;

  const _LogSuccessBottomSheet({
    required this.onGoHome,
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
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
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

              const SizedBox(height: 56),

              CircleAvatar(
                radius: 60,
                backgroundColor: const Color(0xFFF1F2F7),
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: CircleAvatar(
                      radius: 27,
                      backgroundColor: AppColors.green,
                      child: Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 48),

              const Text(
                'Log FoG Attack',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Congratulations! You have success logging FoG\nattack',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 20,
                  height: 1.45,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 120),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: onGoHome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Go to Homepage',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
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