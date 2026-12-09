import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/prayer_times_provider.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/prayer_api_service.dart';
import 'services/report_service.dart';
import 'services/storage_service.dart';

/// Runs when a push arrives while the app is in the background or closed.
/// Must be a top-level function. Android already displays the notification,
/// so we have nothing else to do here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // App Check: proves requests come from OUR genuine app, not a script that
  // copied our Firebase keys. Debug builds use a debug token (see GUIDE.md).
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  runApp(
    // MultiProvider makes services and state available to every screen.
    MultiProvider(
      providers: [
        Provider(create: (_) => ReportService()),
        Provider(create: (_) => StorageService()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(
          create: (_) =>
              AuthProvider(AuthService(), NotificationService(messengerKey)),
        ),
        ChangeNotifierProvider(
          create: (_) => PrayerTimesProvider(PrayerApiService()),
        ),
      ],
      child: DhofarApp(messengerKey: messengerKey),
    ),
  );
}
