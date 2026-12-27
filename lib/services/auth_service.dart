import 'package:firebase_auth/firebase_auth.dart';

import 'user_service.dart';

class AuthService {
  AuthService._();

  static final _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;
  static String get uid => _auth.currentUser!.uid;

  static Stream<User?> authChanges() => _auth.authStateChanges();

  static Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  static Future<void> register(String email, String password) =>
      _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  static Future<void> signOut() async {
    if (currentUser != null) {
      await UserService.setOnline(false);
    }
    await _auth.signOut();
  }

  /// Turns Firebase error codes into short, readable messages.
  static String describe(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'That email address looks wrong.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Wrong email or password.';
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'weak-password':
          return 'Use a password with at least 6 characters.';
        case 'too-many-requests':
          return 'Too many attempts. Try again in a minute.';
        case 'network-request-failed':
          return 'No internet connection.';
      }
      return error.message ?? error.code;
    }
    return error.toString();
  }
}
