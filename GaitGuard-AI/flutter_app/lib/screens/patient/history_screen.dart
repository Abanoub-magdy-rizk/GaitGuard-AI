import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/fog_attack_record.dart';

class HistoryScreen extends StatefulWidget {
  final List<FogAttackRecord> attacks;

  const HistoryScreen({
    super.key,
    required this.attacks,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedTab = 0;

  List<FogAttackRecord> get _filteredAttacks {
    final now = DateTime.now();

    if (_selectedTab == 0) {
      final from = now.subtract(const Duration(days: 7));
      return widget.attacks.where((attack) {
        return attack.startTime.isAfter(from);
      }).toList();
    }

    if (_selectedTab == 1) {
      final from = now.subtract(const Duration(days: 30));
      return widget.attacks.where((attack) {
        return attack.startTime.isAfter(from);
      }).toList();
    }

    final from = now.subtract(const Duration(days: 90));
    return widget.attacks.where((attack) {
      return attack.startTime.isAfter(from);
    }).toList();
  }

  Map<int, int> get _weekCounts {
    final counts = <int, int>{
      DateTime.monday: 0,
      DateTime.tuesday: 0,
      DateTime.wednesday: 0,
      DateTime.thursday: 0,
      DateTime.friday: 0,
      DateTime.saturday: 0,
      DateTime.sunday: 0,
    };

    for (final attack in _filteredAttacks) {
      counts[attack.startTime.weekday] = (counts[attack.startTime.weekday] ?? 0) + 1;
    }

    return counts;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}';
  }

  String _formatTime(DateTime date) {
    final int hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;
    final String minute = date.minute.toString().padLeft(2, '0');
    final String period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  Color _severityBg(String severity) {
    if (severity == 'Mild') return const Color(0xFFC4F1CD);
    if (severity == 'Moderate') return const Color(0xFFFFE2B8);
    return const Color(0xFFFFB9B9);
  }

  Color _severityText(String severity) {
    if (severity == 'Mild') return AppColors.green;
    if (severity == 'Moderate') return Colors.orange;
    return AppColors.red;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAttacks;

    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _HistoryHeader(),

            const SizedBox(height: 24),

            _HistoryTabs(
              selectedIndex: _selectedTab,
              onChanged: (index) {
                setState(() {
                  _selectedTab = index;
                });
              },
            ),

            const SizedBox(height: 16),

            _WeeklyEpisodesCard(
              counts: _weekCounts,
            ),

            const SizedBox(height: 22),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.borderGrey),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Attacks',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 18),

                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No attacks recorded yet.',
                          style: TextStyle(
                            color: AppColors.bodyGrey,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                  else
                    ...filtered.take(8).map(
                          (attack) => Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatDate(attack.startTime),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatTime(attack.startTime),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Container(
                                  width: 86,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _severityBg(attack.severity),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Text(
                                    attack.severity,
                                    style: TextStyle(
                                      color: _severityText(attack.severity),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader();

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
          'Your History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        const Icon(
          Icons.history,
          size: 26,
          color: Colors.black,
        ),
      ],
    );
  }
}

class _HistoryTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _HistoryTabs({
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = ['Week', 'Month', '3 Months'];

    return Row(
      children: List.generate(tabs.length, (index) {
        final selected = selectedIndex == index;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == tabs.length - 1 ? 0 : 12,
            ),
            child: SizedBox(
              height: 32,
              child: OutlinedButton(
                onPressed: () => onChanged(index),
                style: OutlinedButton.styleFrom(
                  backgroundColor:
                      selected ? AppColors.lightBlue : const Color(0xFFFDFDFD),
                  side: BorderSide(
                    color: selected ? AppColors.lightBlue : AppColors.borderGrey,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: selected ? AppColors.primaryBlue : Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _WeeklyEpisodesCard extends StatelessWidget {
  final Map<int, int> counts;

  const _WeeklyEpisodesCard({
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    final days = [
      _DayData('Mon', DateTime.monday),
      _DayData('Tue', DateTime.tuesday),
      _DayData('Wed', DateTime.wednesday),
      _DayData('Thu', DateTime.thursday),
      _DayData('Fri', DateTime.friday),
      _DayData('Sat', DateTime.saturday),
      _DayData('Sun', DateTime.sunday),
    ];

    final maxValue = counts.values.isEmpty
        ? 1
        : counts.values.reduce((a, b) => a > b ? a : b).clamp(1, 5);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Episodes This Week',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 210,
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderGrey),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final value = counts[day.weekday] ?? 0;
                final barHeight = value == 0 ? 8.0 : (value / maxValue) * 120;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 24,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: day.weekday == DateTime.wednesday
                              ? const Color(0xFFF23B33)
                              : const Color(0xFF2E7BEF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        day.label,
                        style: const TextStyle(
                          color: AppColors.bodyGrey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayData {
  final String label;
  final int weekday;

  const _DayData(this.label, this.weekday);
}