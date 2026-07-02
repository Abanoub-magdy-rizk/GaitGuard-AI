import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import 'edit_profile_screen.dart';
import 'sos_screen.dart';
import '../../services/app_notification_service.dart';
import '../../services/emergency_service.dart';
import 'patient_information_screen.dart';
import 'sensor_settings_screen.dart';
import 'how_to_wear_sensor_screen.dart';
import 'freezing_safety_tips_screen.dart';
import '../../services/firebase_auth_service.dart';
import '../splash_screen.dart';
import '../chat/chat_screen.dart';
class ProfileScreen extends StatelessWidget {
  final AppUser user;
  final VoidCallback onOpenHistory;
  final int totalFog30d;
  final String lastAttack;
  final int highRiskEpisodes30d;
  final int avgFogDurationMinutes30d;
  final ValueChanged<AppUser> onUserUpdated;

  const ProfileScreen({
    super.key,
    required this.onOpenHistory,
    required this.user,
    required this.totalFog30d,
    required this.lastAttack,
    required this.highRiskEpisodes30d,
    required this.avgFogDurationMinutes30d,
    required this.onUserUpdated,
  });

  Future<void> _openEditProfile(BuildContext context) async {
    final updatedUser = await Navigator.push<AppUser>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: user),
      ),
    );

    if (updatedUser != null) {
      onUserUpdated(updatedUser);
    }
  }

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


  Future<void> _sendEmergency(BuildContext context) async {
    final result = await EmergencyService.instance.sendSos(
      patientName: 'Patient',
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.smsOpened || result.callOpened
              ? 'SOS opened with emergency location.'
              : 'SOS notification saved. Check emergency contacts and permissions.',
        ),
      ),
    );
  }

  Future<void> _testNotification(BuildContext context) async {
    await AppNotificationService.instance.showEmergencyNotification(
      title: 'GaitGuard Alert',
      body: 'Notification system is working.',
    );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification sent.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String lastAttackLabel =
        lastAttack == '--' ? 'No attacks' : 'Today, $lastAttack';

    final String lastAttackTime = lastAttack == '--' ? '--' : lastAttack;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
        20,
        28, 
        20, 
        140 + MediaQuery.of(context).viewPadding.bottom,
        ),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.arrow_back,
                    size: 32,
                    color: Colors.black,
                  ),
                ),
                const Spacer(),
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

            const SizedBox(height: 24),

            _ProfileHeaderCard(
              user: user,
              onEditPressed: () => _openEditProfile(context),
            ),

            const SizedBox(height: 22),

        _ProfileStatsRow(
  totalFog30d: totalFog30d,
  lastAttackLabel: lastAttackLabel,
  lastAttackTime: lastAttackTime,
  highRiskEpisodes30d: highRiskEpisodes30d,
  avgFogDurationMinutes30d: avgFogDurationMinutes30d,
),

const SizedBox(height: 18),

_SensorQuickActionsGroup(
  onWearSensor: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HowToWearSensorScreen(),
      ),
    );
  },
  onSensorSettings: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SensorSettingsScreen(),
      ),
    );
  },
  onSafetyTips: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FreezingSafetyTipsScreen(),
      ),
    );
  },
),

const SizedBox(height: 28),

_ProfileMenuGroup(
              height: 292,
              children: [
                _ProfileMenuItem(
                  icon: Icons.chat_bubble_outline,
                  title: 'Chat with Doctor',
                  onTap: () {
                    final doctorId = user.doctorId.isEmpty ? 'doctor_demo' : user.doctorId;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          currentUserId: user.uid,
                          currentUserName: user.name.isEmpty ? 'Patient' : user.name,
                          otherUserId: doctorId,
                          otherUserName: 'Doctor',
                          title: 'Doctor Chat',
                        ),
                      ),
                    );
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.shield_outlined,
                  title: 'Emergency SOS',
                  onTap: () => _sendEmergency(context),
                ),
                _ProfileMenuItem(
                  icon: Icons.badge_outlined,
                  title: 'Patient Information',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PatientInformationScreen(user: user),
                      ),
                    );
                  },
                ),
                _ProfileMenuItem(
                  icon: Icons.article_outlined,
                  title: 'History',
                  onTap: onOpenHistory,
                ),
                _ProfileMenuItem(
  icon: Icons.verified_user_outlined,
  title: 'Safety Guidance',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FreezingSafetyTipsScreen(),
      ),
    );
  },
),
              ],
            ),

            const SizedBox(height: 28),

            _ProfileMenuGroup(
              height: 226,
              showDividers: true,
              children: [
                _ProfileMenuItem(
                  icon: Icons.help_outline,
                  title: 'Customer Support',
                  onTap: () {},
                ),
                _ProfileMenuItem(
                  icon: Icons.lock_outline,
                  title: 'Security Settings',
                  onTap: () {},
                ),
                _ProfileMenuItem(
                  icon: Icons.notifications_active_outlined,
                  title: 'Test Notification',
                  onTap: () => _testNotification(context),
                ),
                
                _ProfileMenuItem(
  icon: Icons.logout,
  title: 'Logout',
  onTap: () => _logout(context),
),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  final AppUser user;
  final VoidCallback onEditPressed;

  const _ProfileHeaderCard({
    required this.user,
    required this.onEditPressed,
  });




  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 130,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: user.imagePath.isEmpty
                  ? Container(
                      width: 104,
                      height: 101,
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Icons.person,
                        size: 58,
                        color: Colors.white,
                      ),
                    )
                  : (user.imagePath.startsWith('assets/')
                      ? Image.asset(
                          user.imagePath,
                          width: 104,
                          height: 101,
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(user.imagePath),
                          width: 104,
                          height: 101,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 104,
                              height: 101,
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.person, size: 58, color: Colors.white),
                            );
                          },
                        )),
            ),
          ),

          Positioned(
            left: 135,
            top: 30,
            child: Text(
              user.name,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Positioned(
            left: 135,
            top: 80,
            child: Row(
              children: [
                Text(
                  'Age: ${user.age}',
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 12,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 11),
                Text(
                  user.gender,
                  style: const TextStyle(
                    color: AppColors.bodyGrey,
                    fontSize: 12,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            right: 0,
            top: 45,
            child: SizedBox(
              width: 96,
              height: 35,
              child: ElevatedButton(
                onPressed: onEditPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lightBlue,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.edit_square,
                      size: 18,
                      color: Colors.black,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Edit Profile',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatsRow extends StatelessWidget {
  final int totalFog30d;
  final String lastAttackLabel;
  final String lastAttackTime;
  final int highRiskEpisodes30d;
  final int avgFogDurationMinutes30d;

  const _ProfileStatsRow({
    required this.totalFog30d,
    required this.lastAttackLabel,
    required this.lastAttackTime,
    required this.highRiskEpisodes30d,
    required this.avgFogDurationMinutes30d,
  });




  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.monitor_heart,
            iconColor: Colors.blue,
            title: 'Total Freezing',
            subtitle: 'Attacks (30d)',
            value: '$totalFog30d',
            changeText: '20 %',
            changeColor: const Color(0xFFC02E28),
            showChange: true,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatCard(
            icon: Icons.calendar_month,
            iconColor: Colors.blue,
            title: 'Last Attack',
            subtitle: lastAttackLabel,
            value: lastAttackTime,
            showChange: false,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatCard(
            icon: Icons.alarm,
            iconColor: Colors.orange,
            title: 'High Risk',
            subtitle: 'Episodes (30d)',
            value: '$highRiskEpisodes30d',
            changeText: '33%',
            changeColor: const Color(0xFFC02E28),
            showChange: true,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatCard(
            icon: Icons.warning_amber_outlined,
            iconColor: AppColors.green,
            title: 'Avg Freezing',
            subtitle: 'Duration (30d)',
            value: '$avgFogDurationMinutes30d min',
            changeText: '10%',
            changeColor: AppColors.green,
            showChange: true,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String value;
  final String? changeText;
  final Color? changeColor;
  final bool showChange;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    this.changeText,
    this.changeColor,
    this.showChange = false,
  });




  @override
  Widget build(BuildContext context) {
    return Container(
      height: 133,
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        border: Border.all(color: const Color(0xFFDADADA)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: const Color(0xFFF6F6F6),
            child: Icon(
              icon,
              color: iconColor,
              size: 18,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.bodyGrey,
              fontSize: 10,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          if (showChange)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.arrow_upward,
                  color: changeColor,
                  size: 17,
                ),
                const SizedBox(width: 3),
                Text(
                  changeText ?? '',
                  style: TextStyle(
                    color: changeColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ProfileMenuGroup extends StatelessWidget {
  final List<Widget> children;
  final bool showDividers;
  final double height;

  const _ProfileMenuGroup({
    required this.children,
    required this.height,
    this.showDividers = false,
  });




  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];

    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);

      if (showDividers && i != children.length - 1) {
        items.add(
          const Divider(
            height: 1,
            color: Color(0xFFECEFF3),
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: items,
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });




  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Row(
            children: [
              Icon(
                icon,
                size: 28,
                color: Colors.black,
              ),
              const SizedBox(width: 30),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF121212),
                  fontSize: 14,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _SensorQuickActionsGroup extends StatelessWidget {
  final VoidCallback onWearSensor;
  final VoidCallback onSensorSettings;
  final VoidCallback onSafetyTips;

  const _SensorQuickActionsGroup({
    required this.onWearSensor,
    required this.onSensorSettings,
    required this.onSafetyTips,
  });




  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SensorActionItem(
          title: 'How to wear the sensor',
          subtitle: 'Step-by-step guide.',
          imagePath: 'assets/images/sensor_ankle.png',
          onTap: onWearSensor,
        ),
        const SizedBox(height: 12),
        _SensorActionItem(
          title: 'Sensor Settings',
          subtitle: 'Connection, sound & more.',
          icon: Icons.bluetooth,
          onTap: onSensorSettings,
        ),
        const SizedBox(height: 12),
        _SensorActionItem(
          title: 'Freezing Safety Tips',
          subtitle: 'Stay steady. Stay safe.',
          icon: Icons.verified_user_outlined,
          onTap: onSafetyTips,
        ),
      ],
    );
  }
}

class _SensorActionItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imagePath;
  final IconData? icon;
  final VoidCallback onTap;

  const _SensorActionItem({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.imagePath,
    this.icon,
  });




  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 83,
      width: double.infinity,
      child: Material(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: [
              SizedBox(
                width: 99,
                height: 83,
                child: Center(
                  child: imagePath != null
                      ? Image.asset(
                          imagePath!,
                          width: 99,
                          height: 80,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.accessibility_new,
                              size: 44,
                              color: Colors.black,
                            );
                          },
                        )
                      : Icon(
                          icon ?? Icons.info_outline,
                          size: icon == Icons.bluetooth ? 58 : 44,
                          color: Colors.black,
                        ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF747474),
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(
                  Icons.chevron_right,
                  size: 34,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
