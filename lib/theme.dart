import 'package:flutter/material.dart';

/// Shared colors/text styles so every page matches the mockups.
class AppColors {
  static const bg = Color(0xFFF9FFF8); // pale mint background
  static const bgDark = Color(0xFFD9EBD2); // slightly deeper mint (cards row)
  static const primary = Color(0xFF4CAF50); // main green
  static const primaryDark = Color(0xFF2E7D32);
  static const card = Color(0xFFFFFFFF);
  static const expenseRed = Color(0xFFE53935);
  static const savingGreen = Color(0xFF43A047);
  static const tipYellow = Color(0xFFFFE082);
  static const tipYellowDark = Color(0xFFF9A825);
  static const successYellowBg = Color(0xFFFFF3C4);
  static const textDark = Color(0xFF1B5E20);
  static const textGrey = Color(0xFF6B7C6B);
}

ThemeData buildAppTheme() {
  return ThemeData(
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Roboto',
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    ),
    useMaterial3: true,
  );
}
