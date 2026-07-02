import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';
import '../../services/firestore_user_service.dart';
import 'patient_overview_screen.dart';

class DoctorPatientsScreen extends StatelessWidget {
  final AppUser doctor;

  const DoctorPatientsScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<List<AppUser>>(
        stream: FirestoreUserService.instance.watchAllPatientsForDemo(),
        builder: (context, snapshot) {
          final patients = snapshot.data ?? const <AppUser>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 135),
            children: [
              Text('Patient Records', style: TextStyle(color: AppColors.primaryText(context), fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text('Review patients, open reports, and start chat.', style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(padding: EdgeInsets.only(top: 80), child: Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)))
              else if (patients.isEmpty)
                _EmptyCard(doctorUid: doctor.uid)
              else
                ...patients.map((patient) => _PatientRecordCard(
                      patient: patient,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => PatientOverviewScreen(doctor: doctor, patient: patient)));
                      },
                    )),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String doctorUid;
  const _EmptyCard({required this.doctorUid});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.cardBackground(context), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border(context))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.people_outline, color: AppColors.primaryBlue, size: 40),
          const SizedBox(height: 12),
          Text('No patients yet', style: TextStyle(color: AppColors.primaryText(context), fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          SelectableText('Assign patients by setting doctorId = $doctorUid in Firestore users documents.', style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _PatientRecordCard extends StatelessWidget {
  final AppUser patient;
  final VoidCallback onTap;

  const _PatientRecordCard({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.cardBackground(context),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border(context))),
            child: Row(
              children: [
                CircleAvatar(radius: 28, backgroundColor: AppColors.lightBlue, child: Text(patient.name.isEmpty ? 'P' : patient.name[0].toUpperCase(), style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w900))),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(patient.name.isEmpty ? 'Unnamed patient' : patient.name, style: TextStyle(color: AppColors.primaryText(context), fontSize: 17, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(patient.diagnosis.isEmpty ? 'PD monitoring patient' : patient.diagnosis, style: TextStyle(color: AppColors.secondaryText(context), fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(patient.patientCode.isEmpty ? '#PT-${patient.uid.substring(0, patient.uid.length < 5 ? patient.uid.length : 5).toUpperCase()}' : patient.patientCode, style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w900)),
                  ]),
                ),
                const Icon(Icons.chevron_right, color: AppColors.primaryBlue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
