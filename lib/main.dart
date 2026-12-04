import 'package:edu_connect/app.dart';
import 'package:edu_connect/data/datasources/local/hive_service.dart';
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
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase optional for demo / offline development.
  }

  runApp(
    const ProviderScope(
      child: EduConnectApp(),
    ),
  );
}
