import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class FirestoreUserService {
  FirestoreUserService._();

  static final FirestoreUserService instance = FirestoreUserService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection {
    return _firestore.collection('users');
  }

  Future<void> createUserProfile(AppUser user) async {
    await _usersCollection.doc(user.uid).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await _usersCollection.doc(uid).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return AppUser.fromMap(doc.data()!);
  }

  Future<void> updateUserProfile(AppUser user) async {
    await _usersCollection.doc(user.uid).update({
      ...user.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<AppUser> updateUserRole({
    required AppUser user,
    required String role,
  }) async {
    final updatedUser = user.copyWith(role: role);

    final Map<String, dynamic> extraData = {};

    if (role == 'doctor') {
      extraData.addAll({
        'specialty': user.specialty.isEmpty ? 'Neurology' : user.specialty,
        'clinicName': user.clinicName,
      });
    }

    if (role == 'patient') {
      extraData.addAll({
        'patientCode': user.patientCode.isEmpty
            ? '#PT-${user.uid.substring(0, 5).toUpperCase()}'
            : user.patientCode,
        'diagnosis': user.diagnosis.isEmpty ? 'PD - Stage 3' : user.diagnosis,
      });
    }

    await _usersCollection.doc(user.uid).update({
      'role': role,
      ...extraData,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return updatedUser.copyWith(
      role: role,
      specialty: extraData['specialty']?.toString(),
      clinicName: extraData['clinicName']?.toString(),
      patientCode: extraData['patientCode']?.toString(),
      diagnosis: extraData['diagnosis']?.toString(),
    );
  }

  Stream<List<AppUser>> watchDoctorPatients(String doctorUid) {
    return _usersCollection
        .where('role', isEqualTo: 'patient')
        .where('doctorId', isEqualTo: doctorUid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AppUser.fromMap(doc.data());
      }).toList();
    });
  }

  Stream<List<AppUser>> watchAllPatientsForDemo() {
    return _usersCollection
        .where('role', isEqualTo: 'patient')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AppUser.fromMap(doc.data());
      }).toList();
    });
  }

  Future<void> assignPatientToDoctor({
    required String patientUid,
    required String doctorUid,
  }) async {
    await _usersCollection.doc(patientUid).update({
      'doctorId': doctorUid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}