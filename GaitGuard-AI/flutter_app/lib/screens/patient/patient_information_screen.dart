import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/app_user.dart';

class TreatingDoctor {
  final String name;
  final String specialty;
  final String phone;
  final String hospital;
  final String startedAt;
  final String notes;

  const TreatingDoctor({
    required this.name,
    required this.specialty,
    required this.phone,
    required this.hospital,
    required this.startedAt,
    required this.notes,
  });
}

class PatientInformationScreen extends StatelessWidget {
  final AppUser user;

  const PatientInformationScreen({
    super.key,
    required this.user,
  });

  List<TreatingDoctor> get _doctors => const [
        TreatingDoctor(
          name: 'Dr. Mina Nabil',
          specialty: 'Neurologist',
          phone: '+201000000000',
          hospital: 'Neuro Care Clinic',
          startedAt: 'Jan 2026',
          notes: 'Reviews freezing episodes and medication response.',
        ),
        TreatingDoctor(
          name: 'Dr. Sara Adel',
          specialty: 'Physiotherapy',
          phone: '+201111111111',
          hospital: 'Movement Therapy Center',
          startedAt: 'Mar 2026',
          notes: 'Gait training and balance exercises.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground(context),
      appBar: AppBar(
        title: const Text('Patient Information'),
        backgroundColor: AppColors.pageBackground(context),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          _SectionCard(
            title: 'Personal & Medical Profile',
            icon: Icons.badge_outlined,
            children: [
              _InfoRow('Name', user.name.isEmpty ? 'Patient' : user.name),
              _InfoRow('Patient ID', user.patientCode.isEmpty ? user.uid : user.patientCode),
              _InfoRow('Age', user.age == 0 ? '--' : '${user.age}'),
              _InfoRow('Gender', user.gender),
              _InfoRow('Phone', user.phone.isEmpty ? '--' : user.phone),
              _InfoRow('Diagnosis', user.diagnosis.isEmpty ? 'Parkinson Freezing of Gait' : user.diagnosis),
              _InfoRow('Stage', user.diseaseStage.isEmpty ? 'Not set' : user.diseaseStage),
              _InfoRow('Blood type', user.bloodType.isEmpty ? 'Not set' : user.bloodType),
              _InfoRow('Address', user.address.isEmpty ? 'Not set' : user.address),
              _InfoRow('Medication', user.medicationSummary.isEmpty ? 'Not set' : user.medicationSummary),
              _InfoRow('Emergency notes', user.emergencyNotes.isEmpty ? 'No notes' : user.emergencyNotes),
            ],
          ),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'Treating Doctors',
            icon: Icons.medical_services_outlined,
            children: _doctors
                .map((doctor) => _DoctorCard(doctor: doctor))
                .toList(),
          ),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'Device & AI Notes',
            icon: Icons.memory_outlined,
            children: const [
              _InfoRow('Device position', 'Left leg, arrow direction upward'),
              _InfoRow('Motors', 'Two vibration motors touching fast-response nerves'),
              _InfoRow('AI classes', 'Walking / Pre-FOG / FOG'),
              _InfoRow('Data policy', 'Only approved FOG events are used for retraining'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.lightBlue.withOpacity(0.3),
                child: Icon(icon, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(label, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontWeight: FontWeight.w700)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final TreatingDoctor doctor;

  const _DoctorCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 6),
          _InfoRow('Specialty', doctor.specialty),
          _InfoRow('Phone', doctor.phone),
          _InfoRow('Clinic', doctor.hospital),
          _InfoRow('Started', doctor.startedAt),
          _InfoRow('Notes', doctor.notes),
        ],
      ),
    );
  }
}
