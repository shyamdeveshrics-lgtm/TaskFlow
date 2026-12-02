import 'package:flutter/material.dart';

/// Centralized Apple-inspired design tokens and ThemeData for TaskFlow.
class AppTheme {
  AppTheme._();

  // Brand & Apple-inspired system palette
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF5F6F8);
  static const Color cardBorder = Color(0xFFECEEF2);
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color appleBlue = Color(0xFF007AFF);
  static const Color appleGreen = Color(0xFF34C759);
  static const Color appleOrange = Color(0xFFFF9500);
  static const Color applePurple = Color(0xFFAF52DE);

  /// Clean light theme with white background and subtle Material 3 defaults.
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: appleBlue,
        brightness: Brightness.light,
        surface: background,
      ),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: appleBlue,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        indicatorColor: appleBlue.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? appleBlue : textSecondary,
          );
        }),
      ),
    );
  }
}
