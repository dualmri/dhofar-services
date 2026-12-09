import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_exception.dart';
import '../core/constants.dart';

/// Talks to Firebase Authentication. No UI code here: screens never call
/// Firebase directly, they go through a Provider that uses this service.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Emits the signed-in user, or null when signed out.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AppException(_mapAuthError(e.code));
    }
  }

  Future<void> register(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Create a profile document. Security rules only let a user write
      // their OWN document (users/{their uid}).
      await _db
          .collection(AppConstants.usersCollection)
          .doc(cred.user!.uid)
          .set({
        'email': cred.user!.email,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseAuthException catch (e) {
      throw AppException(_mapAuthError(e.code));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AppException(_mapAuthError(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// A user is an admin if a document admins/{uid} exists.
  /// Only you (in the Firebase console) can create that document: the rules
  /// block every write to `admins` from the app.
  Future<bool> isAdmin(String uid) async {
    try {
      final doc =
          await _db.collection(AppConstants.adminsCollection).doc(uid).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  /// Convert Firebase error codes into our translation keys.
  /// Note: we deliberately show the same message for "wrong password" and
  /// "user not found" so attackers cannot discover which emails exist.
  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'errInvalidCredentials';
      case 'email-already-in-use':
        return 'errEmailInUse';
      case 'weak-password':
        return 'errPasswordWeak';
      case 'too-many-requests':
        return 'errTooManyRequests';
      case 'network-request-failed':
        return 'errNetwork';
      default:
        return 'errUnknown';
    }
  }
}
