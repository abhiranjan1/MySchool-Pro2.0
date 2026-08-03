import 'package:edu_connect/app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();
  } catch (_) {
    // Hive init stub — boxes registered in data layer later.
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
