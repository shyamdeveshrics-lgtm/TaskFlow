import 'package:flutter/material.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/home/presentation/screens/home_screen.dart';

/// Root MaterialApp configuration for TaskFlow.
class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
