import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  FirebaseAuthService._();

  static final FirebaseAuthService instance = FirebaseAuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> updatePassword(String newPassword) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No logged in user.');
    }

    await user.updatePassword(newPassword.trim());
  }

  Future<void> updateEmail(String newEmail) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No logged in user.');
    }

    await user.verifyBeforeUpdateEmail(newEmail.trim());
  }
}