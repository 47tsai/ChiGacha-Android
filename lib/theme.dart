import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// chi-system 設計 tokens（淺／深兩套），與 ChiGacha 網站一致。
/// 原生介面一律用 context.chi 取色，不要寫死 Colors.xxx，
/// 也不要再用靜態色值——外殼要跟網站主題（chi-theme-mode）同步切換。
class ChiPalette extends ThemeExtension<ChiPalette> {
  const ChiPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.accent,
    required this.brand,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.borderSubtle,
    required this.borderStrong,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color accent;
  final Color brand;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color borderSubtle;
  final Color borderStrong;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  static const light = ChiPalette(
    canvas: Color(0xFFF7F8FA),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFEDF0F4),
    accent: Color(0xFF2563EB),
    brand: Color(0xFF4A88FC),
    onAccent: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF17191F),
    textSecondary: Color(0xFF4A5568),
    textMuted: Color(0xFF5F6B7A),
    borderSubtle: Color(0xFFE2E6EC),
    borderStrong: Color(0xFFC6CDD6),
    success: Color(0xFF05834E),
    warning: Color(0xFF9E6600),
    danger: Color(0xFFD73220),
    info: Color(0xFF3B63FB),
  );

  static const dark = ChiPalette(
    canvas: Color(0xFF131519),
    surface: Color(0xFF1B1E24),
    surfaceRaised: Color(0xFF23272F),
    surfaceSunken: Color(0xFF0D0F12),
    accent: Color(0xFF6B9BFF),
    brand: Color(0xFF4A88FC),
    onAccent: Color(0xFF131519),
    textPrimary: Color(0xFFF2F4F7),
    textSecondary: Color(0xFFB9C0CC),
    textMuted: Color(0xFF8B94A1),
    borderSubtle: Color(0xFF2A2F38),
    borderStrong: Color(0xFF3D434E),
    success: Color(0xFF099D59),
    warning: Color(0xFFBA7C00),
    danger: Color(0xFFFC432E),
    info: Color(0xFF5681FF),
  );

  static ChiPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  @override
  ChiPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? accent,
    Color? brand,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? borderSubtle,
    Color? borderStrong,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
  }) {
    return ChiPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      accent: accent ?? this.accent,
      brand: brand ?? this.brand,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
    );
  }

  @override
  ChiPalette lerp(ThemeExtension<ChiPalette>? other, double t) {
    if (other is! ChiPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return ChiPalette(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      surfaceSunken: mix(surfaceSunken, other.surfaceSunken),
      accent: mix(accent, other.accent),
      brand: mix(brand, other.brand),
      onAccent: mix(onAccent, other.onAccent),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textMuted: mix(textMuted, other.textMuted),
      borderSubtle: mix(borderSubtle, other.borderSubtle),
      borderStrong: mix(borderStrong, other.borderStrong),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      danger: mix(danger, other.danger),
      info: mix(info, other.info),
    );
  }
}

extension ChiThemeContext on BuildContext {
  ChiPalette get chi =>
      Theme.of(this).extension<ChiPalette>() ?? ChiPalette.dark;
}

/// ThemeMode 與網站 localStorage `chi-theme-mode` 的字串互轉。
String themeModeName(ThemeMode mode) => switch (mode) {
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
    };

ThemeMode parseThemeMode(String? name) => switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

const _radius = 12.0;

RoundedRectangleBorder _shape([Color? side]) => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
      side: side == null ? BorderSide.none : BorderSide(color: side),
    );

/// 狀態列／導覽列跟目前實際亮度走。
SystemUiOverlayStyle chiSystemUiOverlayStyle(Brightness brightness) {
  final c = ChiPalette.of(brightness);
  final dark = brightness == Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: c.canvas,
    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    statusBarBrightness: dark ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: c.surface,
    systemNavigationBarIconBrightness:
        dark ? Brightness.light : Brightness.dark,
  );
}

ThemeData chiTheme(Brightness brightness) {
  final c = ChiPalette.of(brightness);
  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.surfaceRaised,
    onPrimaryContainer: c.textPrimary,
    secondary: c.brand,
    onSecondary: c.onAccent,
    secondaryContainer: c.surfaceRaised,
    onSecondaryContainer: c.textPrimary,
    tertiary: c.info,
    onTertiary: c.onAccent,
    tertiaryContainer: c.surfaceRaised,
    onTertiaryContainer: c.textPrimary,
    error: c.danger,
    onError: c.onAccent,
    errorContainer: c.surfaceRaised,
    onErrorContainer: c.textPrimary,
    surface: c.surface,
    onSurface: c.textPrimary,
    surfaceDim: c.canvas,
    surfaceBright: c.surfaceRaised,
    surfaceContainerLowest: c.surfaceSunken,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainerHighest: c.surfaceRaised,
    onSurfaceVariant: c.textSecondary,
    outline: c.borderStrong,
    outlineVariant: c.borderSubtle,
    shadow: c.surfaceSunken,
    scrim: c.surfaceSunken,
    inverseSurface: c.surfaceRaised,
    onInverseSurface: c.textPrimary,
    inversePrimary: c.brand,
  );

  final buttonStyle = FilledButton.styleFrom(
    backgroundColor: c.accent,
    foregroundColor: c.onAccent,
    disabledBackgroundColor: c.surfaceRaised,
    disabledForegroundColor: c.textMuted,
    minimumSize: const Size.fromHeight(48),
    shape: _shape(),
    textStyle: const TextStyle(fontSize: 16),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    extensions: [c],
    scaffoldBackgroundColor: c.canvas,
    canvasColor: c.canvas,
    cardColor: c.surface,
    dividerColor: c.borderSubtle,
    textTheme: TextTheme(
      displayLarge: TextStyle(color: c.textPrimary),
      displayMedium: TextStyle(color: c.textPrimary),
      displaySmall: TextStyle(color: c.textPrimary),
      headlineLarge: TextStyle(color: c.textPrimary),
      headlineMedium: TextStyle(color: c.textPrimary),
      headlineSmall: TextStyle(color: c.textPrimary),
      titleLarge: TextStyle(color: c.textPrimary),
      titleMedium: TextStyle(color: c.textPrimary),
      titleSmall: TextStyle(color: c.textPrimary),
      bodyLarge: TextStyle(color: c.textPrimary),
      bodyMedium: TextStyle(color: c.textPrimary),
      bodySmall: TextStyle(color: c.textSecondary),
      labelLarge: TextStyle(color: c.textPrimary),
      labelMedium: TextStyle(color: c.textSecondary),
      labelSmall: TextStyle(color: c.textMuted),
    ),
    iconTheme: IconThemeData(color: c.textSecondary),
    appBarTheme: AppBarThemeData(
      backgroundColor: c.canvas,
      foregroundColor: c.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: chiSystemUiOverlayStyle(brightness),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: _shape(c.borderSubtle),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
    filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        shape: _shape(),
        textStyle: const TextStyle(fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: c.surfaceSunken,
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.borderStrong),
        minimumSize: const Size.fromHeight(48),
        shape: _shape(c.borderStrong),
        textStyle: const TextStyle(fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surfaceSunken,
      hintStyle: TextStyle(color: c.textMuted),
      labelStyle: TextStyle(color: c.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: BorderSide(color: c.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: BorderSide(color: c.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: BorderSide(color: c.accent),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: BorderSide(color: c.danger),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: c.surface,
      selectedItemColor: c.accent,
      unselectedItemColor: c.textMuted,
      selectedLabelStyle: const TextStyle(fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontSize: 12),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: _shape(c.borderSubtle),
      titleTextStyle: TextStyle(color: c.textPrimary, fontSize: 18),
      contentTextStyle: TextStyle(color: c.textSecondary, fontSize: 14),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surfaceRaised,
      contentTextStyle: TextStyle(color: c.textPrimary),
      actionTextColor: c.accent,
      shape: _shape(c.borderSubtle),
      behavior: SnackBarBehavior.floating,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? c.onAccent : c.textMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? c.accent : c.surfaceRaised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? c.accent : c.borderStrong,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: c.surfaceSunken,
        foregroundColor: c.textSecondary,
        selectedBackgroundColor: c.accent,
        selectedForegroundColor: c.onAccent,
        side: BorderSide(color: c.borderStrong),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: c.borderSubtle,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: ListTileThemeData(
      tileColor: c.surface,
      textColor: c.textPrimary,
      iconColor: c.textSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_radius)),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent),
  );
}
