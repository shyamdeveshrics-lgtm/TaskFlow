import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseReady = DefaultFirebaseOptions.isConfigured;
  if (firebaseReady) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // ProviderScope stores the state of all Riverpod providers across the app.
  runApp(
    ProviderScope(
      child: TaskFlowApp(firebaseConfigured: firebaseReady),
    ),
  );
}
