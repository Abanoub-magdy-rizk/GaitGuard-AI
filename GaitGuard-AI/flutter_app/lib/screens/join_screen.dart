import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/app_user.dart';
import '../services/firestore_user_service.dart';
import '../widgets/app_logo.dart';
import 'doctor/doctor_main_screen.dart';
import 'patient/patient_main_screen.dart';

class JoinScreen extends StatefulWidget {
  static const String routeName = '/join';

  final AppUser user;

  const JoinScreen({
    super.key,
    required this.user,
  });

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  bool _isLoading = false;

  Future<void> _openPatientHome() async {
    await _updateRoleAndNavigate('patient');
  }

  Future<void> _openDoctorHome() async {
    await _updateRoleAndNavigate('doctor');
  }

  Future<void> _updateRoleAndNavigate(String role) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedUser = await FirestoreUserService.instance.updateUserRole(
        user: widget.user,
        role: role,
      );

      if (!mounted) return;

      if (role == 'patient') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PatientMainScreen(user: updatedUser),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DoctorMainScreen(),
          ),
        );
      }
    } catch (e) {
      _showMessage(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(
              top: 96,
              left: 20,
              right: 20,
              child: Center(
                child: AppLogo(
                  width: 350,
                  height: 155,
                ),
              ),
            ),

            Positioned(
              top: 292,
              left: 42,
              right: 42,
              child: Row(
                children: [
                  const Expanded(
                    child: Divider(
                      color: AppColors.borderGrey,
                      thickness: 0.7,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    color: Colors.white,
                    child: const Text(
                      'Join as',
                      style: TextStyle(
                        color: AppColors.textBlack,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(
                      color: AppColors.borderGrey,
                      thickness: 0.7,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              top: 396,
              left: 20,
              right: 20,
              child: _JoinButton(
                title: 'Patient',
                loading: _isLoading,
                onPressed: _openPatientHome,
              ),
            ),

            Positioned(
              top: 480,
              left: 20,
              right: 20,
              child: _JoinButton(
                title: 'Doctor / Caregiver',
                loading: _isLoading,
                onPressed: _openDoctorHome,
              ),
            ),

            if (_isLoading)
              const Positioned(
                left: 0,
                right: 0,
                top: 570,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: Center(
                child: Container(
                  width: 134,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.darkText,
                    borderRadius: BorderRadius.circular(100),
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

class _JoinButton extends StatelessWidget {
  final String title;
  final bool loading;
  final VoidCallback onPressed;

  const _JoinButton({
    required this.title,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(
            color: AppColors.borderGrey,
            width: 1,
          ),
          disabledBackgroundColor: Colors.white.withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: AppColors.textBlack,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}