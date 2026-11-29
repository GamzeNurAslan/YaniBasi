import 'package:flutter/material.dart';

/// Palet: docs/ui/tasarim-kurallari.md §1 (yeni tasarım v1.3). Renkler yalnızca buradan alınır.
abstract final class AppColors {
  static const primary = Color(0xFF2F5D50); // çam
  static const primaryDark = Color(0xFF21443A); // çam koyu
  static const seafoam = Color(0xFFDFEAE4); // çam açığı
  static const clay = Color(0xFFA85C24); // kil: yalnızca "şimdi/bugün"
  static const peach = Color(0xFFF5E4DA); // ten
  static const aqua = Color(0xFFE0EBEF); // gök
  static const butter = Color(0xFFF9E3C3); // bal (kayısı)
  static const canvas = Color(0xFFFBFAF7); // kâğıt: sayfa zemini
  static const white = Color(0xFFFFFFFF);
  static const paper = Color(0xFFF3EFE8); // kum: iç kutu
  static const mist = Color(0xFFF3EFE8); // kum: giriş alanı
  static const stone = Color(0xFFE8E3DA); // çizgi
  static const pebble = Color(0xFFD3CCBF); // çizgi koyu (metin değil)
  static const deep = Color(0xFF1D2624); // mürekkep: başlık ve değerler
  static const ink = Color(0xFF3D4643); // gövde
  static const muted = Color(0xFF5F6763); // soluk
  static const error = Color(0xFFA8323E); // hata
  static const errorSoft = Color(0xFFF8E1E3); // hata açığı
}

const _colorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.primary,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.seafoam,
  onPrimaryContainer: AppColors.primaryDark,
  secondary: AppColors.clay,
  onSecondary: AppColors.white,
  secondaryContainer: AppColors.seafoam,
  onSecondaryContainer: AppColors.primaryDark,
  tertiary: AppColors.primary,
  onTertiary: AppColors.white,
  tertiaryContainer: AppColors.aqua,
  onTertiaryContainer: AppColors.deep,
  error: AppColors.error,
  onError: AppColors.white,
  errorContainer: AppColors.errorSoft,
  onErrorContainer: AppColors.deep,
  surface: AppColors.canvas,
  onSurface: AppColors.ink,
  surfaceContainerLowest: AppColors.white,
  surfaceContainerLow: AppColors.white,
  surfaceContainer: AppColors.paper,
  surfaceContainerHigh: AppColors.mist,
  surfaceContainerHighest: AppColors.stone,
  onSurfaceVariant: AppColors.muted,
  outline: AppColors.pebble,
  outlineVariant: AppColors.stone,
  surfaceTint: Colors.transparent,
  shadow: AppColors.deep,
  inverseSurface: AppColors.deep,
  onInverseSurface: AppColors.white,
  inversePrimary: AppColors.seafoam,
  scrim: AppColors.deep,
);

const _serif = 'Fraunces';
const _sans = 'DMSans';
const _tabular = [FontFeature.tabularFigures()];

TextStyle _s(
  String family,
  double size,
  FontWeight weight,
  double height,
  Color color, {
  double? letterSpacing,
  List<FontFeature>? features,
}) => TextStyle(
  fontFamily: family,
  fontSize: size,
  fontWeight: weight,
  height: height,
  color: color,
  letterSpacing: letterSpacing,
  fontFeatures: features,
);

TextTheme _textTheme() => TextTheme(
  displayLarge: _s(
    _serif,
    84,
    FontWeight.w400,
    1.0,
    AppColors.deep,
    letterSpacing: -3,
    features: _tabular,
  ),
  displayMedium: _s(
    _serif,
    48,
    FontWeight.w400,
    1.08,
    AppColors.deep,
    features: _tabular,
  ),
  displaySmall: _s(
    _serif,
    40,
    FontWeight.w400,
    1.1,
    AppColors.deep,
    letterSpacing: -0.8,
  ),
  headlineMedium: _s(
    _serif,
    30,
    FontWeight.w400,
    1.2,
    AppColors.deep,
    letterSpacing: -0.45,
  ),
  headlineSmall: _s(
    _serif,
    22,
    FontWeight.w400,
    1.27,
    AppColors.deep,
    letterSpacing: -0.2,
  ),
  titleLarge: _s(_sans, 17, FontWeight.w600, 1.41, AppColors.deep),
  titleMedium: _s(_sans, 15, FontWeight.w600, 1.33, AppColors.deep),
  titleSmall: _s(_sans, 14, FontWeight.w600, 1.43, AppColors.deep),
  bodyLarge: _s(_sans, 16, FontWeight.w400, 1.5, AppColors.ink),
  bodyMedium: _s(_sans, 16, FontWeight.w400, 1.5, AppColors.ink),
  bodySmall: _s(_sans, 13, FontWeight.w400, 1.38, AppColors.muted),
  labelLarge: _s(_sans, 16, FontWeight.w600, 1.25, AppColors.ink),
  labelMedium: _s(
    _sans,
    12,
    FontWeight.w600,
    1.33,
    AppColors.muted,
    letterSpacing: 0.96,
  ),
  labelSmall: _s(_sans, 12, FontWeight.w500, 1.33, AppColors.muted),
);

OutlineInputBorder _border(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );

ThemeData buildAppTheme() {
  final text = _textTheme();
  final shape16 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: _colorScheme,
    fontFamily: _sans,
    scaffoldBackgroundColor: AppColors.canvas,
  );
  return base.copyWith(
    textTheme: text,
    cardTheme: CardThemeData(
      elevation: 0,
      color: AppColors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.stone),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.canvas,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleTextStyle: text.titleLarge,
      iconTheme: const IconThemeData(color: AppColors.deep),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.focused) || s.contains(WidgetState.error)
            ? AppColors.white
            : AppColors.mist,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: _border(Colors.transparent),
      enabledBorder: _border(Colors.transparent),
      focusedBorder: _border(AppColors.primary, 1.5),
      errorBorder: _border(AppColors.error, 1.5),
      focusedErrorBorder: _border(AppColors.error, 1.5),
      errorStyle: const TextStyle(color: AppColors.error),
      hintStyle: const TextStyle(color: AppColors.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        textStyle: text.labelLarge,
        shape: shape16,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.deep,
        textStyle: text.labelLarge,
        side: const BorderSide(color: AppColors.pebble),
        shape: shape16,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: AppColors.primary,
        textStyle: text.labelLarge,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.white,
      indicatorColor: AppColors.seafoam,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? _s(_sans, 12, FontWeight.w600, 1.33, AppColors.primary)
            : _s(_sans, 12, FontWeight.w500, 1.33, AppColors.muted),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.muted,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(side: BorderSide(color: AppColors.pebble)),
      backgroundColor: AppColors.white,
      selectedColor: AppColors.seafoam,
      checkmarkColor: AppColors.primaryDark,
      showCheckmark: true,
      labelPadding: const EdgeInsets.symmetric(horizontal: 14),
      labelStyle: _s(_sans, 14, FontWeight.w500, 1.3, AppColors.ink),
      secondaryLabelStyle: _s(
        _sans,
        14,
        FontWeight.w600,
        1.3,
        AppColors.primaryDark,
      ),
      side: const BorderSide(color: AppColors.pebble),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: const BorderSide(color: AppColors.pebble, width: 1.75),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.white),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.pebble,
      ),
      thumbColor: const WidgetStatePropertyAll(AppColors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.pebble,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: text.headlineSmall,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: AppColors.pebble,
      modalBarrierColor: AppColors.deep.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.deep,
      contentTextStyle: const TextStyle(color: AppColors.white),
      actionTextColor: AppColors.seafoam,
      behavior: SnackBarBehavior.floating,
      shape: shape16,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      extendedTextStyle: _s(_sans, 15, FontWeight.w600, 1.3, AppColors.white),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.stone,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.stone,
      linearMinHeight: 8,
    ),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      titleTextStyle: text.titleMedium,
      subtitleTextStyle: text.bodySmall,
    ),
  );
}
