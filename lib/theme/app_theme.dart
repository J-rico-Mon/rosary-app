import 'package:material_ui/material_ui.dart';

/// Colors from the Rosary App design (light theme).
abstract final class AppColors {
  static const canvas = Color(0xFFF6F1E9);
  static const surface = Color(0xFFFFFDF9);
  static const subtle = Color(0xFFEDE5D8);
  static const accentSoft = Color(0xFFF1E4CC);
  static const primary = Color(0xFF2C3A5A);
  static const primaryDeep = Color(0xFF1D2740);
  static const ink = Color(0xFF1E2433);
  static const inkSecondary = Color(0xFF6B6559);
  static const accentText = Color(0xFF7E5F31);
  static const gold = Color(0xFFB08D57);
  static const border = Color(0xFFE3DACB);
  static const toggleOff = Color(0xFFC9BEAC);
  static const danger = Color(0xFF9B3B2E);
  static const onPrimary = Color(0xFFFFFDF9);

  /// Text on dark backgrounds that should sit back a little (about 75%).
  static const onPrimaryMuted = Color(0xC0FFFDF9);

  /// Quiet fills on dark backgrounds (about 14%).
  static const onPrimaryFaint = Color(0x24FFFDF9);
}

/// Type scale from the design: Cormorant Garamond for headings and prayers,
/// DM Sans for everything else.
/// Both fonts are bundled in assets/fonts, so the app looks right offline from the first launch.
abstract final class AppText {
  static const serifFamily = 'CormorantGaramond';
  static const sansFamily = 'DMSans';

  static TextStyle serif(
    double size, {
    double? lineHeight,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
    bool italic = false,
  }) =>
      TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        height: lineHeight == null ? null : lineHeight / size,
        fontWeight: weight,
        color: color,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      );

  static TextStyle sans(
    double size, {
    double? lineHeight,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: sansFamily,
        fontSize: size,
        height: lineHeight == null ? null : lineHeight / size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
      );

  static TextStyle display({Color color = AppColors.ink}) => serif(36, lineHeight: 42, color: color);
  static TextStyle title({Color color = AppColors.ink}) => serif(28, lineHeight: 34, color: color);
  static TextStyle heading({Color color = AppColors.ink}) =>
      sans(17, lineHeight: 24, weight: FontWeight.w600, color: color);
  static TextStyle body({Color color = AppColors.ink}) => sans(15, lineHeight: 22, color: color);
  static TextStyle bodyStrong({Color color = AppColors.ink}) =>
      sans(15, lineHeight: 22, weight: FontWeight.w500, color: color);
  static TextStyle small({Color color = AppColors.inkSecondary}) => sans(13, lineHeight: 18, color: color);
  static TextStyle label({Color color = AppColors.ink}) =>
      sans(16, lineHeight: 20, weight: FontWeight.w600, color: color);

  /// Use with an upper-cased string.
  static TextStyle overline({Color color = AppColors.inkSecondary}) =>
      sans(11, lineHeight: 16, weight: FontWeight.w600, color: color, letterSpacing: 1.1);
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: AppText.sansFamily,
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.surface),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.primary : AppColors.toggleOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
  );
}
