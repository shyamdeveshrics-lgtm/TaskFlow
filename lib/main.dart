import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/app/taskflow_app.dart';

void main() {
  // ProviderScope stores the state of all Riverpod providers across the app.
  runApp(
    const ProviderScope(
      child: TaskFlowApp(),
    ),
  );
}
