import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/fog_attack_record.dart';
import '../../services/firestore_attack_service.dart';
import '../../services/firestore_user_service.dart';

class DoctorAnalyticsScreen extends StatelessWidget {
  final AppUser doctor;

  const DoctorAnalyticsScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<List<AppUser>>(
        stream: FirestoreUserService.instance.watchAllPatientsForDemo(),
        builder: (context, patientsSnapshot) {
          final patients = patientsSnapshot.data ?? const <AppUser>[];
          return FutureBuilder<_AnalyticsData>(
            future: _loadAnalytics(patients),
            builder: (context, snapshot) {
              final data = snapshot.data ?? const _AnalyticsData(totalPatients: 0, totalFogEvents: 0, highRiskEvents: 0, avgEventsPerPatient: 0);
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 135),
                children: [
                  Text('Analytics', style: TextStyle(color: AppColors.primaryText(context), fontSize: 26, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text('AI and patient risk overview.', style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w700)),
                  const SizedBox(height: 18),
                  Row(children: [
                    Expanded(child: _StatCard(title: 'Patients', value: '${data.totalPatients}', icon: Icons.people_alt_outlined)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatCard(title: 'FOG Events', value: '${data.totalFogEvents}', icon: Icons.warning_amber_outlined)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _StatCard(title: 'High Risk', value: '${data.highRiskEvents}', icon: Icons.trending_up)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatCard(title: 'Avg / Patient', value: data.avgEventsPerPatient.toStringAsFixed(1), icon: Icons.analytics_outlined)),
                  ]),
                  const SizedBox(height: 18),
                  _PipelineCard(),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<_AnalyticsData> _loadAnalytics(List<AppUser> patients) async {
    int total = 0;
    int high = 0;
    for (final p in patients) {
      final attacks = await FirestoreAttackService.instance.getUserAttacks(p.uid);
      total += attacks.length;
      high += attacks.where((a) => a.severity.toLowerCase() == 'severe').length;
    }
    return _AnalyticsData(
      totalPatients: patients.length,
      totalFogEvents: total,
      highRiskEvents: high,
      avgEventsPerPatient: patients.isEmpty ? 0 : total / patients.length,
    );
  }
}

class _AnalyticsData {
  final int totalPatients;
  final int totalFogEvents;
  final int highRiskEvents;
  final double avgEventsPerPatient;

  const _AnalyticsData({required this.totalPatients, required this.totalFogEvents, required this.highRiskEvents, required this.avgEventsPerPatient});
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.cardBackground(context), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border(context))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppColors.primaryBlue, size: 30),
        const SizedBox(height: 12),
        Text(value, style: TextStyle(color: AppColors.primaryText(context), fontSize: 28, fontWeight: FontWeight.w900)),
        Text(title, style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _PipelineCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.cardBackground(context), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border(context))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('AI Pipeline Status', style: TextStyle(color: AppColors.primaryText(context), fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        _Step(text: 'Dataset upload: Ready'),
        _Step(text: 'Doctor approval: Connected to Firestore'),
        _Step(text: 'CNN retraining: Server module next'),
        _Step(text: 'XGBoost update: ESP32 module next'),
      ]),
    );
  }
}

class _Step extends StatelessWidget {
  final String text;
  const _Step({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        const Icon(Icons.check_circle, color: AppColors.successGreen, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.w700))),
      ]),
    );
  }
}
