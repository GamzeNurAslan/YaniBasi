import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF407C87);
  static const rose = Color(0xFF89687D);
  static const peach = Color(0xFFFCD8CC);
  static const cream = Color(0xFFFFF7EC);
  static const aqua = Color(0xFFA7E0E9);
  static const seafoam = Color(0xFFA5DBDD);
  static const mist = Color(0xFFEEF1F6);
  static const paper = Color(0xFFF7F2EF);
  static const stone = Color(0xFFE1DDD2);
  static const pebble = Color(0xFFBFBBAF);
  static const ink = Color(0xFF555A54);
  static const error = Color(0xFF9C4A3F);
}

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.aqua,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.rose,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.peach,
    onSecondaryContainer: AppColors.ink,
    surface: AppColors.cream,
    onSurface: AppColors.ink,
    surfaceContainerHighest: AppColors.mist,
    outline: AppColors.pebble,
    outlineVariant: AppColors.stone,
    error: AppColors.error,
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.cream,
  );
}
