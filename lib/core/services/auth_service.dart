import 'package:firebase_auth/firebase_auth.dart';

/// Wraps Firebase Auth so the rest of the app reads a stable uid instead of
/// touching [FirebaseAuth] directly. Every Firestore path and quota record is
/// scoped to this uid; [requireUid] guarantees a session exists before any
/// repository write.
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  /// Emits the current user (or null) across sign-in / sign-out / app restart.
  Stream<User?> get authState => _auth.authStateChanges();

  /// The active uid, or null when no session is established yet. Every read of
  /// [currentUser] is guarded so a stale null never leaks into a Firestore path.
  String? get currentUid {
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      return currentUser.uid;
    }
    return null;
  }

  /// Returns a guaranteed uid, signing in anonymously if needed. Repositories
  /// call this before any Firestore write so paths are never empty.
  Future<String> requireUid() async {
    var user = _auth.currentUser;
    if (user == null) {
      final credential = await _auth.signInAnonymously();
      user = credential.user;
    }
    if (user == null) {
      throw const AuthError('Unable to establish an anonymous session.');
    }
    return user.uid;
  }

  Future<void> signOut() => _auth.signOut();
}

class AuthError implements Exception {
  const AuthError(this.message);
  final String message;

  @override
  String toString() => 'AuthError: $message';
}
