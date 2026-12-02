import 'package:firebase_auth/firebase_auth.dart';

/// Error thrown by [AuthService]. [message] is already friendly and can be
/// shown directly to the user.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Wraps FirebaseAuth so the screens never talk to Firebase directly.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// The signed-in user, or null.
  User? get currentUser => _auth.currentUser;

  /// Emits whenever the user signs in or out.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Like [authStateChanges] but also emits when the profile changes
  /// (e.g. the display name is set right after sign up).
  Stream<User?> get userChanges => _auth.userChanges();

  /// Name to show in the UI: display name, else the part of the email
  /// before the @, else "User".
  static String nameOf(User? user) {
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = user?.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'User';
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  Future<void> signOut() => _auth.signOut();

  // ---------------------------------------------------------------------
  // Edit profile. Each method changes ONE thing, so the screen can save
  // only what the user edited.
  // ---------------------------------------------------------------------

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('You are signed out. Please log in again');
    }
    return user;
  }

  /// Firebase asks for a recent login before changing the email or the
  /// password, so we confirm the current password first.
  Future<void> reauthenticate(String currentPassword) async {
    final user = _requireUser();
    final email = user.email;
    if (email == null) throw const AuthException('This account has no email');
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthException('Current password is incorrect');
      }
      throw AuthException(_message(e));
    }
  }

  Future<void> updateDisplayName(String name) async {
    final user = _requireUser();
    try {
      await user.updateDisplayName(name.trim());
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  /// Call [reauthenticate] first.
  Future<void> updatePassword(String newPassword) async {
    final user = _requireUser();
    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  /// Sends a confirmation link to [newEmail]. The account email changes
  /// only after the user taps that link. Call [reauthenticate] first.
  Future<void> updateEmail(String newEmail) async {
    final user = _requireUser();
    try {
      await user.verifyBeforeUpdateEmail(newEmail.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'email-already-in-use':
        return 'An account already exists for this email';
      case 'weak-password':
        return 'Password is too weak';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'network-request-failed':
        return 'No internet connection';
      case 'requires-recent-login':
        return 'Please confirm your current password and try again';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase';
      default:
        return e.message ?? 'Something went wrong. Try again';
    }
  }
}
