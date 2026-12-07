import 'package:edu_connect/app.dart';
import 'package:edu_connect/core/services/notification_service.dart';
import 'package:edu_connect/data/datasources/local/hive_service.dart';
import 'package:edu_connect/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await HiveService.instance.init();
  } catch (_) {
    // Hive optional — local persistence falls back when init fails.
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase optional for demo / offline development.
  }

  // Local notifications always work; FCM only activates once Firebase has
  // actually initialized above (see NotificationService.initFirebaseMessaging).
  await NotificationService.instance.init();
  await NotificationService.instance.initFirebaseMessaging();

  runApp(const ProviderScope(child: EduConnectApp()));
}
