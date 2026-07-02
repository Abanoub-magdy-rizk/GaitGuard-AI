import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/emergency_service.dart';

class SosScreen extends StatelessWidget {
  final String userName;
  final String emergencyPhoneNumber;

  const SosScreen({
    super.key,
    required this.userName,
    required this.emergencyPhoneNumber,
  });

  Future<void> _openPhoneApp(BuildContext context) async {
    final result = await EmergencyService.instance.sendSos(
      patientName: userName.isEmpty ? 'Patient' : userName,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.callOpened || result.smsOpened
              ? 'Emergency SMS/call opened with location.'
              : 'Could not open emergency apps. Please check permissions and contacts.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 30,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _UserGreeting(userName: userName),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.notifications_none,
                      size: 30,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              top: 154,
              left: 34,
              right: 34,
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(
                    color: Color(0xFF424B5A),
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Inter',
                  ),
                  children: [
                    TextSpan(text: 'Help is just a click away!\n'),
                    TextSpan(text: 'Click '),
                    TextSpan(
                      text: 'Emergency button',
                      style: TextStyle(
                        color: Color(0xFFF23B33),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: ' to call the help.'),
                  ],
                ),
              ),
            ),

            const Positioned(
              top: 236,
              left: 36,
              right: 36,
              child: _EmergencyCircle(),
            ),

            Positioned(
              left: 20,
              right: 20,
              top: 574,
              child: SizedBox(
                height: 64,
                child: ElevatedButton(
                  onPressed: () => _openPhoneApp(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF23B33),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                        color: Color(0xFFDADADA),
                        width: 1,
                      ),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.phone,
                        color: Colors.white,
                        size: 24,
                      ),
                      SizedBox(width: 28),
                      Text(
                        'Emergency call',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              left: 21,
              right: 21,
              top: 653,
              child: SizedBox(
                height: 64,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFFDFDFD),
                    foregroundColor: Colors.black,
                    side: const BorderSide(
                      color: Color(0xFFDADADA),
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'I`m Okay',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      height: 1,
                      fontWeight: FontWeight.w600,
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
                    color: Colors.black,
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

class _UserGreeting extends StatelessWidget {
  final String userName;

  const _UserGreeting({
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 177,
      height: 50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hey!',
            style: TextStyle(
              color: Color(0xFF424B5A),
              fontSize: 14,
              height: 1.55,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            userName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF212121),
              fontSize: 20,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyCircle extends StatelessWidget {
  const _EmergencyCircle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 317,
      height: 317,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 317,
            height: 317,
            decoration: const BoxDecoration(
              color: AppColors.sosLight1,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 293,
            height: 293,
            decoration: const BoxDecoration(
              color: AppColors.sosLight2,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 267,
            height: 267,
            decoration: const BoxDecoration(
              color: AppColors.sosLight3,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 241,
            height: 241,
            decoration: const BoxDecoration(
              color: AppColors.sosRed,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'Emergency',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.9,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}