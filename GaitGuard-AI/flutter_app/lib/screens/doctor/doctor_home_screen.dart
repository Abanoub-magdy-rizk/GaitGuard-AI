import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/fog_attack_record.dart';
import '../../services/firestore_attack_service.dart';
import '../../services/firestore_user_service.dart';
import '../../widgets/app_logo.dart';
import 'patient_overview_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  final AppUser doctor;
  final VoidCallback onOpenProfile;

  const DoctorHomeScreen({
    super.key,
    required this.doctor,
    required this.onOpenProfile,
  });

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  int _selectedTab = 0;
  String _searchText = '';

  /// مؤقتًا للـ demo:
  /// true = يعرض كل المرضى الموجودين في users.
  /// بعد ما نربط المرضى بالدكتور عن طريق doctorId خليها false.
  static const bool useDemoAllPatients = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  String _doctorDisplayName() {
    if (widget.doctor.name.trim().isEmpty) return 'Doctor';

    if (widget.doctor.name.toLowerCase().startsWith('dr')) {
      return widget.doctor.name;
    }

    return 'Dr. ${widget.doctor.name}';
  }

  void _openPatientOverview(AppUser patient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientOverviewScreen(
          doctor: widget.doctor,
          patient: patient,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final patientsStream = useDemoAllPatients
        ? FirestoreUserService.instance.watchAllPatientsForDemo()
        : FirestoreUserService.instance.watchDoctorPatients(widget.doctor.uid);

    return SafeArea(
      child: StreamBuilder<List<AppUser>>(
        stream: patientsStream,
        builder: (context, snapshot) {
          final allPatients = snapshot.data ?? [];

          final searchedPatients = allPatients.where((patient) {
            final query = _searchText.toLowerCase().trim();

            if (query.isEmpty) return true;

            return patient.name.toLowerCase().contains(query) ||
                patient.patientCode.toLowerCase().contains(query) ||
                patient.diagnosis.toLowerCase().contains(query);
          }).toList();

          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 135),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(
                  doctor: widget.doctor,
                  onOpenProfile: widget.onOpenProfile,
                ),

                const SizedBox(height: 18),

                Text(
                  _greeting,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                Text(
                  _doctorDisplayName(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Here is your patient overview',
                  style: TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: _SearchBox(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _searchText = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    _FilterButton(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Filter will be added later.'),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                _Tabs(
                  selectedIndex: _selectedTab,
                  onChanged: (index) {
                    setState(() {
                      _selectedTab = index;
                    });
                  },
                ),

                const SizedBox(height: 20),

                if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: CircularProgressIndicator(
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  )
                else if (searchedPatients.isEmpty)
                  _EmptyPatientsCard(
                    useDemoAllPatients: useDemoAllPatients,
                    doctorUid: widget.doctor.uid,
                  )
                else
                  ...searchedPatients.map(
                    (patient) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _PatientCardWithStats(
                        patient: patient,
                        selectedTab: _selectedTab,
                        onTap: () => _openPatientOverview(patient),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AppUser doctor;
  final VoidCallback onOpenProfile;

  const _Header({
    required this.doctor,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppLogo(
          width: 116,
          height: 48,
        ),
        const Spacer(),
        GestureDetector(
          onTap: onOpenProfile,
          child: _UserAvatar(
            user: doctor,
            radius: 26,
            fallbackIcon: Icons.local_hospital_outlined,
          ),
        ),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBox({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Search ...',
          hintStyle: const TextStyle(
            color: Color(0xFF9EADBE),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF9EADBE),
            size: 28,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.borderGrey,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final VoidCallback onTap;

  const _FilterButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 56,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(
            color: Color(0xFFC8DBF1),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Icon(
          Icons.tune,
          color: AppColors.primaryBlue,
          size: 26,
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _Tabs({
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = ['All', 'High Risk', 'Recent Alerts'];

    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF7FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: List.generate(
          tabs.length,
          (index) {
            final selected = index == selectedIndex;

            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primaryBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.bodyGrey,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PatientCardWithStats extends StatelessWidget {
  final AppUser patient;
  final int selectedTab;
  final VoidCallback onTap;

  const _PatientCardWithStats({
    required this.patient,
    required this.selectedTab,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<FogAttackRecord>>(
      stream: FirestoreAttackService.instance.watchUserAttacks(patient.uid),
      builder: (context, snapshot) {
        final attacks = snapshot.data ?? [];
        final stats = _PatientStats.fromAttacks(attacks);

        final bool visibleByTab = selectedTab == 0 ||
            (selectedTab == 1 && stats.isHighRisk) ||
            (selectedTab == 2 && stats.hasRecentAlert);

        if (!visibleByTab) {
          return const SizedBox.shrink();
        }

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderGrey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _UserAvatar(
                    user: patient,
                    radius: 34,
                    fallbackIcon: Icons.person,
                  ),

                  const SizedBox(width: 14),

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
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            _RiskBadge(highRisk: stats.isHighRisk),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'ID: ${patient.patientCode.isEmpty ? '#PT-${patient.uid.substring(0, 5).toUpperCase()}' : patient.patientCode}',
                          style: const TextStyle(
                            color: AppColors.bodyGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          patient.diagnosis.isEmpty
                              ? 'PD - Stage 3'
                              : patient.diagnosis,
                          style: const TextStyle(
                            color: AppColors.bodyGrey,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                title: 'Attacks Today',
                                value: stats.attacksToday.toString(),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 34,
                              color: AppColors.borderGrey,
                            ),
                            Expanded(
                              child: _MiniStat(
                                title: 'Last Attack',
                                value: stats.lastAttackTime,
                                alignEnd: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String title;
  final String value;
  final bool alignEnd;

  const _MiniStat({
    required this.title,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.bodyGrey,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RiskBadge extends StatelessWidget {
  final bool highRisk;

  const _RiskBadge({
    required this.highRisk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: highRisk ? const Color(0xFFFFC3C0) : const Color(0xFFC2ECC8),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        highRisk ? 'High Risk' : 'Stable',
        style: TextStyle(
          color: highRisk ? AppColors.red : AppColors.green,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyPatientsCard extends StatelessWidget {
  final bool useDemoAllPatients;
  final String doctorUid;

  const _EmptyPatientsCard({
    required this.useDemoAllPatients,
    required this.doctorUid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Text(
        useDemoAllPatients
            ? 'No patient accounts found yet. Create a patient account from the app, then come back here.'
            : 'No assigned patients yet. Add doctorId to patient document:\n$doctorUid',
        style: const TextStyle(
          color: AppColors.bodyGrey,
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PatientStats {
  final int attacksToday;
  final int total30d;
  final int severe30d;
  final String lastAttackTime;
  final bool isHighRisk;
  final bool hasRecentAlert;

  const _PatientStats({
    required this.attacksToday,
    required this.total30d,
    required this.severe30d,
    required this.lastAttackTime,
    required this.isHighRisk,
    required this.hasRecentAlert,
  });

  factory _PatientStats.fromAttacks(List<FogAttackRecord> attacks) {
    final now = DateTime.now();

    final todayAttacks = attacks.where((attack) {
      return attack.startTime.year == now.year &&
          attack.startTime.month == now.month &&
          attack.startTime.day == now.day;
    }).toList();

    final last30Days = attacks.where((attack) {
      return attack.startTime.isAfter(now.subtract(const Duration(days: 30)));
    }).toList();

    final severe30d = last30Days.where((attack) {
      return attack.severity == 'Severe';
    }).length;

    final lastAttack = attacks.isEmpty ? null : attacks.first;

    final hasRecentAlert = lastAttack != null &&
        now.difference(lastAttack.startTime).inHours <= 24;

    final isHighRisk = todayAttacks.length >= 2 || severe30d >= 1;

    return _PatientStats(
      attacksToday: todayAttacks.length,
      total30d: last30Days.length,
      severe30d: severe30d,
      lastAttackTime: lastAttack == null ? '--' : _formatTime(lastAttack.startTime),
      isHighRisk: isHighRisk,
      hasRecentAlert: hasRecentAlert,
    );
  }

  static String _formatTime(DateTime date) {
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

class _UserAvatar extends StatelessWidget {
  final AppUser user;
  final double radius;
  final IconData fallbackIcon;

  const _UserAvatar({
    required this.user,
    required this.radius,
    required this.fallbackIcon,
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
            return _fallbackAvatar();
          },
        ),
      );
    }

    return _fallbackAvatar();
  }

  Widget _fallbackAvatar() {
    final initial =
        user.name.trim().isEmpty ? '?' : user.name.trim()[0].toUpperCase();

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFEAF3FF),
      child: Text(
        initial,
        style: TextStyle(
          color: AppColors.primaryBlue,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}