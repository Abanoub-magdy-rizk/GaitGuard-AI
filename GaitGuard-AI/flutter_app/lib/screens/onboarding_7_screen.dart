import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'onboarding_9_screen.dart';
class Onboarding7Screen extends StatelessWidget {
  static const String routeName = '/onboarding-7';

  const Onboarding7Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 34),
          child: Column(
            children: [
              const SizedBox(height: 14),

              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: () {
                    // بعدين هنربطها بالصفحة اللي بعدها أو Login.
                  },
                  child: const Text(
                    'skip',
                    style: TextStyle(
                      color: AppColors.textBlack,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Understand.\n Detect. Stay Safe.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textBlack,
                  fontSize: 16,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Gait-guard helps detect and predict freezing of gait (FoG) so you can move with confidence.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 64),

              SizedBox(
                width: 281,
                height: 271,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      right: 10,
                      child: Container(
                        width: 210,
                        height: 210,
                        decoration: const BoxDecoration(
                          color: AppColors.lightBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Image.asset(
                      'assets/images/onboarding_detection.png',
                      width: 281,
                      height: 271,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, Onboarding9Screen.routeName);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: 134,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.textBlack,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}