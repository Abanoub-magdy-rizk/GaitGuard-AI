import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../services/firebase_auth_service.dart';
import '../splash_screen.dart';

class DoctorProfileScreen extends StatelessWidget {
  final AppUser doctor;

  const DoctorProfileScreen({
    super.key,
    required this.doctor,
  });

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuthService.instance.logout();

      if (!context.mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        SplashScreen.routeName,
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceAll('Exception: ', ''),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final specialty =
        doctor.specialty.isEmpty ? 'Neurology' : doctor.specialty;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 135),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Doctor Profile',
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 24),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _DoctorAvatar(
                    doctor: doctor,
                    radius: 48,
                  ),

                  const SizedBox(width: 18),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name.isEmpty ? 'Doctor' : doctor.name,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          specialty,
                          style: const TextStyle(
                            color: AppColors.bodyGrey,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          doctor.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.bodyGrey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            _InfoCard(
              icon: Icons.badge_outlined,
              title: 'Doctor ID',
              value: doctor.uid,
            ),

            const SizedBox(height: 14),

            _InfoCard(
              icon: Icons.phone_outlined,
              title: 'Phone Number',
              value: doctor.phone.isEmpty ? '--' : doctor.phone,
            ),

            const SizedBox(height: 14),

            _InfoCard(
              icon: Icons.local_hospital_outlined,
              title: 'Specialty',
              value: specialty,
            ),

            const SizedBox(height: 14),

            _InfoCard(
              icon: Icons.apartment_outlined,
              title: 'Clinic',
              value: doctor.clinicName.isEmpty ? '--' : doctor.clinicName,
            ),

            const SizedBox(height: 28),

            _ProfileAction(
              icon: Icons.people_outline,
              title: 'My Patients',
              subtitle: 'View and monitor patient cases',
              onTap: () {},
            ),

            const SizedBox(height: 12),

            _ProfileAction(
              icon: Icons.analytics_outlined,
              title: 'Analytics',
              subtitle: 'Patient trends and summaries',
              onTap: () {},
            ),

            const SizedBox(height: 12),

            _ProfileAction(
              icon: Icons.lock_outline,
              title: 'Security Settings',
              subtitle: 'Manage account security',
              onTap: () {},
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 58,
              child: OutlinedButton.icon(
                onPressed: () => _logout(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: AppColors.red,
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(
                  Icons.logout,
                  color: AppColors.red,
                ),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    color: AppColors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorAvatar extends StatelessWidget {
  final AppUser doctor;
  final double radius;

  const _DoctorAvatar({
    required this.doctor,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    if (doctor.imagePath.isNotEmpty) {
      return ClipOval(
        child: Image.asset(
          doctor.imagePath,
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
        doctor.name.trim().isEmpty ? 'D' : doctor.name.trim()[0].toUpperCase();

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

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderGrey),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryBlue,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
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

class _ProfileAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4F7FA),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.black,
                size: 28,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.bodyGrey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.black,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}