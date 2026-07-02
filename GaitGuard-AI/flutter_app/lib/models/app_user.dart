class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final int age;

  /// pending = لسه مختارش Patient أو Doctor.
  /// patient = مريض.
  /// doctor = دكتور / caregiver.
  final String role;

  final String imagePath;

  /// Doctor fields
  final String specialty;
  final String clinicName;

  /// Patient fields
  final String doctorId;
  final String patientCode;
  final String diagnosis;
  final String address;
  final String bloodType;
  final String emergencyNotes;
  final String diseaseStage;
  final String medicationSummary;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.age,
    required this.role,
    this.imagePath = '',
    this.specialty = '',
    this.clinicName = '',
    this.doctorId = '',
    this.patientCode = '',
    this.diagnosis = '',
    this.address = '',
    this.bloodType = '',
    this.emergencyNotes = '',
    this.diseaseStage = '',
    this.medicationSummary = '',

    /// مؤقت فقط عشان أي كود قديم فيه password: ما يكسرش الرن.
    String? password,
  });

  @Deprecated('Password is handled by Firebase Auth, not AppUser.')
  String get password => '';

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? gender,
    int? age,
    String? role,
    String? imagePath,
    String? specialty,
    String? clinicName,
    String? doctorId,
    String? patientCode,
    String? diagnosis,
    String? address,
    String? bloodType,
    String? emergencyNotes,
    String? diseaseStage,
    String? medicationSummary,

    /// مؤقت فقط للتوافق مع الكود القديم.
    String? password,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      role: role ?? this.role,
      imagePath: imagePath ?? this.imagePath,
      specialty: specialty ?? this.specialty,
      clinicName: clinicName ?? this.clinicName,
      doctorId: doctorId ?? this.doctorId,
      patientCode: patientCode ?? this.patientCode,
      diagnosis: diagnosis ?? this.diagnosis,
      address: address ?? this.address,
      bloodType: bloodType ?? this.bloodType,
      emergencyNotes: emergencyNotes ?? this.emergencyNotes,
      diseaseStage: diseaseStage ?? this.diseaseStage,
      medicationSummary: medicationSummary ?? this.medicationSummary,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'age': age,
      'role': role,
      'imagePath': imagePath,
      'specialty': specialty,
      'clinicName': clinicName,
      'doctorId': doctorId,
      'patientCode': patientCode,
      'diagnosis': diagnosis,
      'address': address,
      'bloodType': bloodType,
      'emergencyNotes': emergencyNotes,
      'diseaseStage': diseaseStage,
      'medicationSummary': medicationSummary,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      gender: map['gender']?.toString() ?? 'Male',
      age: map['age'] is int
          ? map['age'] as int
          : int.tryParse(map['age']?.toString() ?? '') ?? 0,
      role: map['role']?.toString() ?? 'pending',
      imagePath: map['imagePath']?.toString() ?? '',
      specialty: map['specialty']?.toString() ?? '',
      clinicName: map['clinicName']?.toString() ?? '',
      doctorId: map['doctorId']?.toString() ?? '',
      patientCode: map['patientCode']?.toString() ?? '',
      diagnosis: map['diagnosis']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      bloodType: map['bloodType']?.toString() ?? '',
      emergencyNotes: map['emergencyNotes']?.toString() ?? '',
      diseaseStage: map['diseaseStage']?.toString() ?? '',
      medicationSummary: map['medicationSummary']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser.fromMap(json);
  }
}
