import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'create_account_screen.dart';

class Onboarding9Screen extends StatefulWidget {
  static const String routeName = '/onboarding-9';

  const Onboarding9Screen({super.key});

  @override
  State<Onboarding9Screen> createState() => _Onboarding9ScreenState();
}

class _Onboarding9ScreenState extends State<Onboarding9Screen> {
  bool _showHelpPopup = false;

  void _showPopupBySwipe() {
    if (_showHelpPopup) return;

    setState(() {
      _showHelpPopup = true;
    });
  }

  void _goToCreateAccount() {
    Navigator.pushNamed(context, CreateAccountScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (_) {
            _showPopupBySwipe();
          },
          child: Stack(
            children: [
              const Positioned(
                top: 28,
                left: 0,
                right: 0,
                child: _HeaderText(),
              ),

              const Positioned(
                left: 26,
                top: 180,
                child: SosCircle(size: 142),
              ),

              const Positioned(
                right: -18,
                top: 210,
                child: SosCircle(size: 115),
              ),

              const Positioned(
                left: 25,
                top: 492,
                child: SosCircle(size: 169),
              ),

              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOut,
                left: 65,
                top: _showHelpPopup ? 336 : 370,
                width: 280,
                height: 236,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: _showHelpPopup ? 1 : 0,
                  child: IgnorePointer(
                    ignoring: !_showHelpPopup,
                    child: const _HelpPopupCard(),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 118,
                child: _DotsIndicator(showHelpPopup: _showHelpPopup),
              ),

              Positioned(
                left: 20,
                right: 20,
                bottom: 54,
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _goToCreateAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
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
                      color: AppColors.textBlack,
                      borderRadius: BorderRadius.circular(100),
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

class _HeaderText extends StatelessWidget {
  const _HeaderText();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 23),
      child: Column(
        children: [
          Text(
            'Alerts& Guidance\nWhen You Need It',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textBlack,
              fontSize: 16,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 20),
          Text(
            'You`ll receive alerts if freezing attack is detected or\npredicted. Follow simple steps to stay safe and\nsteady.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.bodyGrey,
              fontSize: 14,
              height: 1.3,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class SosCircle extends StatelessWidget {
  final double size;

  const SosCircle({
    super.key,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              color: AppColors.sosLight1,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: size * 0.88,
            height: size * 0.88,
            decoration: const BoxDecoration(
              color: AppColors.sosLight2,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: size * 0.75,
            height: size * 0.75,
            decoration: const BoxDecoration(
              color: AppColors.sosLight3,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: size * 0.64,
            height: size * 0.64,
            decoration: const BoxDecoration(
              color: AppColors.sosRed,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                'SOS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpPopupCard extends StatelessWidget {
  const _HelpPopupCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      height: 236,
      padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF150502).withValues(alpha: 0.02),
            offset: const Offset(0, 85),
            blurRadius: 34,
          ),
          BoxShadow(
            color: const Color(0xFF150502).withValues(alpha: 0.03),
            offset: const Offset(0, 48),
            blurRadius: 50,
          ),
          BoxShadow(
            color: const Color(0xFF150502).withValues(alpha: 0.07),
            offset: const Offset(0, 21),
            blurRadius: 70,
          ),
          BoxShadow(
            color: const Color(0xFF150502).withValues(alpha: 0.12),
            offset: const Offset(0, 5),
            blurRadius: 100,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            offset: const Offset(0, 4),
            blurRadius: 4,
          ),
        ],
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Center(
              child: CircleAvatar(
                radius: 37.5,
                backgroundColor: Color(0xFF00D563),
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ),
          ),

          SizedBox(height: 16),

          Text(
            'Help is on the way.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF212121),
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
            ),
          ),

          Text(
            'Read the tips to avoid any\nfurther risks.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF212121),
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w400,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  final bool showHelpPopup;

  const _DotsIndicator({
    required this.showHelpPopup,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Dot(isActive: !showHelpPopup),
        const SizedBox(width: 12),
        _Dot(isActive: showHelpPopup),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  final bool isActive;

  const _Dot({
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF4A90E2) : const Color(0xFF858585),
        shape: BoxShape.circle,
      ),
    );
  }
}