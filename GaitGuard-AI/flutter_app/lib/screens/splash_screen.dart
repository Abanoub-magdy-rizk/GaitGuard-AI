import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/app_user.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_user_service.dart';
import 'create_account_screen.dart';
import 'doctor/doctor_main_screen.dart';
import 'join_screen.dart';
import 'onboarding_7_screen.dart';
import 'patient/patient_main_screen.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = '/';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      _decideStartScreen();
    });
  }

  Future<void> _decideStartScreen() async {
    try {
      final firebaseUser = FirebaseAuthService.instance.currentUser;

      if (firebaseUser == null) {
        _goToOnboarding();
        return;
      }

      final AppUser? appUser =
          await FirestoreUserService.instance.getUserProfile(firebaseUser.uid);

      if (!mounted) return;

      if (appUser == null) {
        await FirebaseAuthService.instance.logout();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const CreateAccountScreen(),
          ),
        );
        return;
      }

      if (appUser.role == 'patient') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PatientMainScreen(user: appUser),
          ),
        );
        return;
      }

      if (appUser.role == 'doctor') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DoctorMainScreen(),
          ),
        );
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => JoinScreen(user: appUser),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _goToOnboarding();
    }
  }

  void _goToOnboarding() {
    Navigator.pushReplacementNamed(
      context,
      Onboarding7Screen.routeName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            const _SoftBackgroundLines(),
            Center(
              child: Image.asset(
                'assets/images/gait_guard_logo.png',
                width: 230,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftBackgroundLines extends StatelessWidget {
  const _SoftBackgroundLines();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 165,
          left: -80,
          right: -80,
          child: Container(
            height: 190,
            decoration: BoxDecoration(
              color: const Color(0xFFF6FAFF),
              borderRadius: BorderRadius.circular(120),
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: -60,
          right: -60,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FBFE),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),
      ],
    );
  }
}