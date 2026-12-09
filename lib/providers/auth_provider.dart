import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

/// State for "who is logged in".
///
/// Provider pattern in one sentence: this class holds state, calls
/// notifyListeners() when it changes, and every widget that "watches" it
/// rebuilds. The UI never touches Firebase directly.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final NotificationService _notificationService;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _isAdmin = false;
  bool _isLoading = false;
  bool _initialized = false;

  AuthProvider(this._authService, this._notificationService) {
    // Firebase remembers the session, so a returning user is logged in
    // automatically. We just listen to the auth state.
    _sub = _authService.authStateChanges().listen(_onAuthChanged);
  }

  User? get user => _user;
  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading;
  bool get initialized => _initialized;

  Future<void> _onAuthChanged(User? user) async {
    _user = user;
    _isAdmin = user == null ? false : await _authService.isAdmin(user.uid);
    _initialized = true;
    notifyListeners();
    if (user != null) {
      await _notificationService.initForUser(user.uid);
    }
  }

  /// Returns null on success, or a translation key for the error message.
  Future<String?> signIn(String email, String password) =>
      _run(() => _authService.signIn(email, password));

  Future<String?> register(String email, String password) =>
      _run(() => _authService.register(email, password));

  Future<String?> sendPasswordReset(String email) =>
      _run(() => _authService.sendPasswordReset(email));

  Future<void> signOut() async {
    final uid = _user?.uid;
    if (uid != null) await _notificationService.removeTokenForUser(uid);
    await _authService.signOut();
  }

  Future<String?> _run(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on AppException catch (e) {
      return e.messageKey;
    } catch (_) {
      return 'errUnknown';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
