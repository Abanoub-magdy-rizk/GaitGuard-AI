import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/fog_attack_record.dart';

class FirestoreAttackService {
  FirestoreAttackService._();

  static final FirestoreAttackService instance = FirestoreAttackService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _attacksCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('attacks');
  }

  Future<void> saveAttack(FogAttackRecord record) async {
    if (record.userId.isEmpty) {
      throw Exception('Cannot save attack without userId.');
    }

    final String attackId = record.id.isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : record.id;

    final fixedRecord = record.copyWith(id: attackId);

    await _attacksCollection(fixedRecord.userId)
        .doc(attackId)
        .set(fixedRecord.toFirestore());
  }

  Future<List<FogAttackRecord>> getUserAttacks(String userId) async {
    final snapshot = await _attacksCollection(userId)
        .orderBy('startTime', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return FogAttackRecord.fromFirestore(doc.data(), doc.id);
    }).toList();
  }

  Stream<List<FogAttackRecord>> watchUserAttacks(String userId) {
    return _attacksCollection(userId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return FogAttackRecord.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }
}