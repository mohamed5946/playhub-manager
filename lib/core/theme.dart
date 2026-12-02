import 'package:flutter/material.dart';

abstract class AppColors {
  static const primary      = Color(0xFF4C83F6);
  static const cyan         = Color(0xFF55C8D9);
  static const background   = Color(0xFF0B1220);
  static const surface      = Color(0xFF111827);
  static const elevated     = Color(0xFF182338);
  static const success      = Color(0xFF22C55E);
  static const warning      = Color(0xFFF59E0B);
  static const danger       = Color(0xFFEF4444);
  static const textPrimary  = Color(0xFFF8FAFC);
  static const textSecondary= Color(0xFF94A3B8);
  static const border       = Color(0xFF1E293B);
}

ThemeData buildPlayHubTheme() {
  final scheme = const ColorScheme.dark(
    primary: AppColors.primary,
    secondary: AppColors.cyan,
    surface: AppColors.surface,
    error: AppColors.danger,
    onPrimary: Colors.white,
    onSecondary: Colors.black,
    onSurface: AppColors.textPrimary,
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    fontFamily: 'Segoe UI',
    fontFamilyFallback: const ['Tahoma', 'Arial', 'Cairo'],
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: AppColors.textPrimary, fontSize: 26),
      titleLarge:     TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontSize: 20),
      titleMedium:    TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontSize: 16),
      bodyMedium:     TextStyle(color: AppColors.textPrimary, fontSize: 14),
      bodySmall:      TextStyle(color: AppColors.textSecondary, fontSize: 13),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.elevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.cyan, width: 1.4),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size(0, 48),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    cardTheme: CardTheme(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    dividerColor: AppColors.border,
    dialogTheme: const DialogTheme(backgroundColor: AppColors.surface),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.elevated,
      contentTextStyle: TextStyle(color: AppColors.textPrimary),
    ),
  );
}