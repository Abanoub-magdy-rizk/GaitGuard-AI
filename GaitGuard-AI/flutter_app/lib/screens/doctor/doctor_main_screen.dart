import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/firestore_user_service.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'doctor_home_screen.dart';
import 'doctor_patients_screen.dart';
import 'doctor_analytics_screen.dart';
import 'doctor_profile_screen.dart';

class DoctorMainScreen extends StatefulWidget {
  static const String routeName = '/doctor-main';

  const DoctorMainScreen({super.key});

  @override
  State<DoctorMainScreen> createState() => _DoctorMainScreenState();
}

class _DoctorMainScreenState extends State<DoctorMainScreen> {
  int _currentIndex = 0;
  AppUser? _doctor;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDoctor();
  }

  Future<void> _loadDoctor() async {
    try {
      final firebaseUser = FirebaseAuthService.instance.currentUser;

      if (firebaseUser == null) {
        throw Exception('No logged in doctor found.');
      }

      final doctor =
          await FirestoreUserService.instance.getUserProfile(firebaseUser.uid);

      if (doctor == null) {
        throw Exception('Doctor profile not found.');
      }

      if (!mounted) return;

      setState(() {
        _doctor = doctor;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _openDoctorProfile() {
    setState(() {
      _currentIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.pageBackground(context),
        body: const Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryBlue,
          ),
        ),
      );
    }

    if (_errorMessage != null || _doctor == null) {
      return Scaffold(
        backgroundColor: AppColors.pageBackground(context),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    final pages = [
      DoctorHomeScreen(
        doctor: _doctor!,
        onOpenProfile: _openDoctorProfile,
      ),
      DoctorPatientsScreen(doctor: _doctor!),
      DoctorAnalyticsScreen(doctor: _doctor!),
      DoctorProfileScreen(
        doctor: _doctor!,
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

class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}