import 'package:flutter/material.dart';

/// Palet: docs/ui/tasarim-kurallari.md §1. Renkler yalnızca buradan alınır.
abstract final class AppColors {
  static const primary = Color(0xFF407C87);
  static const rose = Color(0xFF89687D);
  static const peach = Color(0xFFFCD8CC);
  static const aqua = Color(0xFFA7E0E9);
  static const seafoam = Color(0xFFA5DBDD);
  static const butter = Color(0xFFFBEBC0);
  static const deep = Color(0xFF1F3A40);
  static const mist = Color(0xFFEEF1F6);
  static const paper = Color(0xFFF7F3EE);
  static const stone = Color(0xFFE1DDD2);
  static const pebble = Color(0xFFBFBBAF);
  static const ink = Color(0xFF555A54);
  static const error = Color(0xFF9C4A3F);
  static const white = Color(0xFFFFFFFF);
}

const _colorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.primary,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.seafoam,
  onPrimaryContainer: AppColors.ink,
  secondary: AppColors.rose,
  onSecondary: AppColors.white,
  secondaryContainer: AppColors.peach,
  onSecondaryContainer: AppColors.ink,
  tertiary: AppColors.primary,
  onTertiary: AppColors.white,
  tertiaryContainer: AppColors.aqua,
  onTertiaryContainer: AppColors.ink,
  error: AppColors.error,
  onError: AppColors.white,
  errorContainer: AppColors.peach,
  onErrorContainer: AppColors.ink,
  surface: AppColors.white,
  onSurface: AppColors.ink,
  surfaceContainerLowest: AppColors.white,
  surfaceContainerLow: AppColors.paper,
  surfaceContainer: AppColors.paper,
  surfaceContainerHigh: AppColors.mist,
  surfaceContainerHighest: AppColors.stone,
  onSurfaceVariant: AppColors.ink,
  outline: AppColors.pebble,
  outlineVariant: AppColors.stone,
  surfaceTint: Colors.transparent,
  shadow: AppColors.ink,
  inverseSurface: AppColors.ink,
  onInverseSurface: AppColors.white,
  inversePrimary: AppColors.seafoam,
  scrim: AppColors.ink,
);

OutlineInputBorder _border(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: _colorScheme,
    scaffoldBackgroundColor: AppColors.white,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
        .copyWith(
          headlineMedium: const TextStyle(
            color: AppColors.deep,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
          headlineSmall: const TextStyle(
            color: AppColors.deep,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          titleLarge: const TextStyle(
            color: AppColors.deep,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          titleMedium: const TextStyle(
            color: AppColors.deep,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          bodyLarge: const TextStyle(
            color: AppColors.ink,
            fontSize: 16,
            height: 1.4,
          ),
          bodyMedium: const TextStyle(
            color: AppColors.ink,
            fontSize: 16,
            height: 1.4,
          ),
          bodySmall: const TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            height: 1.4,
          ),
        ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: AppColors.paper,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.stone),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.mist,
      border: _border(Colors.transparent),
      enabledBorder: _border(Colors.transparent),
      focusedBorder: _border(AppColors.primary, 2),
      errorBorder: _border(AppColors.error),
      focusedErrorBorder: _border(AppColors.error, 2),
      errorStyle: const TextStyle(color: AppColors.error),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.pebble),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: AppColors.primary,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.white,
      indicatorColor: AppColors.seafoam,
    ),
    chipTheme: const ChipThemeData(
      shape: StadiumBorder(),
      selectedColor: AppColors.seafoam,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(color: AppColors.white),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
