import '../models/patient_model.dart';

const List<PatientModel> mockPatients = [
  PatientModel(
    name: 'Amir Isaac',
    id: '#PT-84729',
    stage: 'PD - Stage 3',
    attacksToday: 3,
    lastAttack: '02:30 PM',
    highRisk: true,
    imagePath: '',
  ),
  PatientModel(
    name: 'Amina Ahmed',
    id: '#PT-84729',
    stage: 'PD - Stage 2',
    attacksToday: 2,
    lastAttack: '03:30 PM',
    highRisk: true,
    imagePath: '',
  ),
  PatientModel(
    name: 'Sanaa Tharwat',
    id: '#PT-84729',
    stage: 'PD - Stage 3',
    attacksToday: 3,
    lastAttack: '02:30 PM',
    highRisk: false,
    imagePath: '',
  ),
  PatientModel(
    name: 'Yasser Amin',
    id: '#PT-84729',
    stage: 'PD - Stage 3',
    attacksToday: 1,
    lastAttack: '12:15 PM',
    highRisk: false,
    imagePath: '',
  ),
];