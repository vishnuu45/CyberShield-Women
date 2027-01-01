import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  /// Get current Firebase user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Get Firebase ID token for API requests
  Future<String?> getIdToken() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;
      return await user.getIdToken(true);
    } catch (e) {
      rethrow;
    }
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _firebaseAuth.currentUser != null;

  /// Sign out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
