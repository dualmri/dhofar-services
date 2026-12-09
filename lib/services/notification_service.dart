import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../core/constants.dart';

/// Push notifications with Firebase Cloud Messaging (FCM).
///
/// How it works end to end:
/// 1. The app asks permission and registers with FCM, which gives a
///    *token* (an address for this phone).
/// 2. We save the token in users/{uid}.fcmTokens.
/// 3. When an admin changes a report status, the Cloud Function in
///    functions/index.js reads the owner's tokens and sends a notification.
/// 4. App in background/closed: Android shows the notification
///    automatically. App open (foreground): we show a SnackBar ourselves.
class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  NotificationService(this.messengerKey);

  String? _token;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _messageSub;

  Future<void> initForUser(String uid) async {
    try {
      // Android 13+ and iOS show a permission dialog.
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // onRegistered fires with the token now AND every time it changes
      // (reinstall, data cleared...), so the saved token stays up to date.
      await _tokenSub?.cancel();
      _tokenSub = _messaging.onRegistered.listen((token) {
        _token = token;
        _saveToken(uid, token);
      });
      await _messaging.register();

      // Foreground messages: Android does not show them, so we do.
      _messageSub ??= FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (n == null) return;
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('${n.title ?? ''}\n${n.body ?? ''}')),
        );
      });
    } catch (e) {
      // Notifications are a "nice to have": never crash the app for them.
      debugPrint('FCM init failed: $e');
    }
  }

  /// Remove this phone's token on logout so the next user of the phone
  /// does not receive the previous user's notifications.
  Future<void> removeTokenForUser(String uid) async {
    await _tokenSub?.cancel();
    _tokenSub = null;
    final token = _token;
    if (token == null) return;
    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update({
        'fcmTokens': FieldValue.arrayRemove([token]),
      });
    } catch (e) {
      debugPrint('FCM token removal failed: $e');
    }
  }

  Future<void> _saveToken(String uid, String token) {
    return FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .set({
      // arrayUnion = add without duplicates (a user may have 2 phones)
      'fcmTokens': FieldValue.arrayUnion([token]),
    }, SetOptions(merge: true));
  }
}
