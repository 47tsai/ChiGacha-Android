import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// chi-system 深色設計 tokens，與 ChiGacha 網站（gacha.chi.qzz.io）一致。
/// 原生介面一律用這裡的顏色，不要再寫死 Colors.xxx。
class ChiColors {
  ChiColors._();

  static const canvas = Color(0xFF131519);
  static const surface = Color(0xFF1B1E24);
  static const surfaceRaised = Color(0xFF23272F);
  static const surfaceSunken = Color(0xFF0D0F12);
  static const accent = Color(0xFF6B9BFF);
  static const brand = Color(0xFF4A88FC);
  static const onAccent = Color(0xFF131519);
  static const textPrimary = Color(0xFFF2F4F7);
  static const textSecondary = Color(0xFFB9C0CC);
  static const textMuted = Color(0xFF8B94A1);
  static const borderSubtle = Color(0xFF2A2F38);
  static const borderStrong = Color(0xFF3D434E);
  static const success = Color(0xFF099D59);
  static const warning = Color(0xFFBA7C00);
  static const danger = Color(0xFFFC432E);
  static const info = Color(0xFF5681FF);
}

const _radius = 12.0;

RoundedRectangleBorder _shape([Color? side]) => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
      side: side == null ? BorderSide.none : BorderSide(color: side),
    );

/// 狀態列：深色底＋淺色圖示，與網站一致。
const chiSystemUiOverlayStyle = SystemUiOverlayStyle(
  statusBarColor: ChiColors.canvas,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: ChiColors.surface,
  systemNavigationBarIconBrightness: Brightness.light,
);

ThemeData chiTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: ChiColors.accent,
    onPrimary: ChiColors.onAccent,
    primaryContainer: ChiColors.surfaceRaised,
    onPrimaryContainer: ChiColors.textPrimary,
    secondary: ChiColors.brand,
    onSecondary: ChiColors.onAccent,
    secondaryContainer: ChiColors.surfaceRaised,
    onSecondaryContainer: ChiColors.textPrimary,
    tertiary: ChiColors.info,
    onTertiary: ChiColors.onAccent,
    tertiaryContainer: ChiColors.surfaceRaised,
    onTertiaryContainer: ChiColors.textPrimary,
    error: ChiColors.danger,
    onError: ChiColors.onAccent,
    errorContainer: ChiColors.surfaceRaised,
    onErrorContainer: ChiColors.textPrimary,
    surface: ChiColors.surface,
    onSurface: ChiColors.textPrimary,
    surfaceDim: ChiColors.canvas,
    surfaceBright: ChiColors.surfaceRaised,
    surfaceContainerLowest: ChiColors.surfaceSunken,
    surfaceContainerLow: ChiColors.surface,
    surfaceContainer: ChiColors.surface,
    surfaceContainerHigh: ChiColors.surfaceRaised,
    surfaceContainerHighest: ChiColors.surfaceRaised,
    onSurfaceVariant: ChiColors.textSecondary,
    outline: ChiColors.borderStrong,
    outlineVariant: ChiColors.borderSubtle,
    shadow: ChiColors.surfaceSunken,
    scrim: ChiColors.surfaceSunken,
    inverseSurface: ChiColors.surfaceRaised,
    onInverseSurface: ChiColors.textPrimary,
    inversePrimary: ChiColors.brand,
  );

  final buttonStyle = FilledButton.styleFrom(
    backgroundColor: ChiColors.accent,
    foregroundColor: ChiColors.onAccent,
    disabledBackgroundColor: ChiColors.surfaceRaised,
    disabledForegroundColor: ChiColors.textMuted,
    minimumSize: const Size.fromHeight(48),
    shape: _shape(),
    textStyle: const TextStyle(fontSize: 16),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: ChiColors.canvas,
    canvasColor: ChiColors.canvas,
    cardColor: ChiColors.surface,
    dividerColor: ChiColors.borderSubtle,
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: ChiColors.textPrimary),
      displayMedium: TextStyle(color: ChiColors.textPrimary),
      displaySmall: TextStyle(color: ChiColors.textPrimary),
      headlineLarge: TextStyle(color: ChiColors.textPrimary),
      headlineMedium: TextStyle(color: ChiColors.textPrimary),
      headlineSmall: TextStyle(color: ChiColors.textPrimary),
      titleLarge: TextStyle(color: ChiColors.textPrimary),
      titleMedium: TextStyle(color: ChiColors.textPrimary),
      titleSmall: TextStyle(color: ChiColors.textPrimary),
      bodyLarge: TextStyle(color: ChiColors.textPrimary),
      bodyMedium: TextStyle(color: ChiColors.textPrimary),
      bodySmall: TextStyle(color: ChiColors.textSecondary),
      labelLarge: TextStyle(color: ChiColors.textPrimary),
      labelMedium: TextStyle(color: ChiColors.textSecondary),
      labelSmall: TextStyle(color: ChiColors.textMuted),
    ),
    iconTheme: const IconThemeData(color: ChiColors.textSecondary),
    appBarTheme: const AppBarThemeData(
      backgroundColor: ChiColors.canvas,
      foregroundColor: ChiColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: chiSystemUiOverlayStyle,
    ),
    cardTheme: CardThemeData(
      color: ChiColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: _shape(ChiColors.borderSubtle),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
    filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ChiColors.accent,
        shape: _shape(),
        textStyle: const TextStyle(fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: ChiColors.surfaceSunken,
        foregroundColor: ChiColors.textPrimary,
        side: const BorderSide(color: ChiColors.borderStrong),
        minimumSize: const Size.fromHeight(48),
        shape: _shape(ChiColors.borderStrong),
        textStyle: const TextStyle(fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: ChiColors.surfaceSunken,
      hintStyle: const TextStyle(color: ChiColors.textMuted),
      labelStyle: const TextStyle(color: ChiColors.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: ChiColors.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: ChiColors.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: ChiColors.accent),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: ChiColors.danger),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ChiColors.surface,
      selectedItemColor: ChiColors.accent,
      unselectedItemColor: ChiColors.textMuted,
      selectedLabelStyle: TextStyle(fontSize: 12),
      unselectedLabelStyle: TextStyle(fontSize: 12),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: ChiColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: _shape(ChiColors.borderSubtle),
      titleTextStyle:
          const TextStyle(color: ChiColors.textPrimary, fontSize: 18),
      contentTextStyle:
          const TextStyle(color: ChiColors.textSecondary, fontSize: 14),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ChiColors.surfaceRaised,
      contentTextStyle: const TextStyle(color: ChiColors.textPrimary),
      actionTextColor: ChiColors.accent,
      shape: _shape(ChiColors.borderSubtle),
      behavior: SnackBarBehavior.floating,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? ChiColors.onAccent
            : ChiColors.textMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? ChiColors.accent
            : ChiColors.surfaceRaised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? ChiColors.accent
            : ChiColors.borderStrong,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: ChiColors.borderSubtle,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: const ListTileThemeData(
      tileColor: ChiColors.surface,
      textColor: ChiColors.textPrimary,
      iconColor: ChiColors.textSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_radius)),
      ),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: ChiColors.accent),
  );
}
