import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String adminEmail = 'admin@adityauniversity.in';

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  bool get isAdmin =>
      _auth.currentUser?.email?.toLowerCase() ==
      adminEmail.toLowerCase();

  bool isCollegeEmail(String email) =>
      email.trim().toLowerCase().endsWith('@adityauniversity.in');

  Future<String?> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      if (!isCollegeEmail(email)) {
        return 'Only @adityauniversity.in emails are allowed';
      }
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await _auth.currentUser?.updateDisplayName(name.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered';
        case 'weak-password':
          return 'Password must be at least 6 characters';
        case 'invalid-email':
          return 'Invalid email address';
        default:
          return 'Registration failed. Try again';
      }
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      if (!isCollegeEmail(email)) {
        return 'Only @adityauniversity.in emails are allowed';
      }
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email';
        case 'wrong-password':
          return 'Incorrect password';
        case 'invalid-credential':
          return 'Invalid email or password';
        case 'user-disabled':
          return 'This account has been disabled';
        case 'too-many-requests':
          return 'Too many attempts. Try again later';
        default:
          return 'Login failed. Try again';
      }
    }
  }

  Future<void> logout() async => await _auth.signOut();
}