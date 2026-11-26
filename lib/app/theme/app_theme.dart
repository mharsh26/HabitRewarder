import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color positiveGreenFill = Color(0xFF1B7F46);
  static const Color positiveGreenBorder = Color(0xFF145E34);
  static const Color zeroBalanceFill = Color(0xFF2E6F5E);
  static const Color negativeRedFill = Color(0xFFC62828);
  static const Color negativeRedBanner = Color(0xFF8E0000);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: positiveGreenFill,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: positiveGreenFill,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    );
  }
}
