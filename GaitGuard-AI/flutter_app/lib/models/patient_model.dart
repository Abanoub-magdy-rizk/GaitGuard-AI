class PatientModel {
  final String name;
  final String id;
  final String stage;
  final int attacksToday;
  final String lastAttack;
  final bool highRisk;
  final String imagePath;

  const PatientModel({
    required this.name,
    required this.id,
    required this.stage,
    required this.attacksToday,
    required this.lastAttack,
    required this.highRisk,
    required this.imagePath,
  });
}