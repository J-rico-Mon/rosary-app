import 'package:material_ui/material_ui.dart';

/// One full set of colors from the design. [light] and [dark] follow the
/// Round 2 canvas, where each color has its own dark value by role
/// (text, fill or border).
class Palette {
  const Palette({
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.subtle,
    required this.accentSoft,
    required this.primary,
    required this.primaryText,
    required this.primaryDeep,
    required this.ink,
    required this.inkSecondary,
    required this.accentText,
    required this.gold,
    required this.goldFill,
    required this.border,
    required this.toggleOff,
    required this.danger,
    required this.onPrimary,
    required this.onPrimaryMuted,
    required this.onPrimaryFaint,
  });

  final Brightness brightness;
  final Color canvas;
  final Color surface;
  final Color subtle;
  final Color accentSoft;

  /// Fills: buttons, the Today card.
  final Color primary;

  /// Text, icons, outlines and progress marks in the primary color.
  final Color primaryText;
  final Color primaryDeep;
  final Color ink;
  final Color inkSecondary;
  final Color accentText;

  /// Gold for text, icons and outlines.
  final Color gold;

  /// Gold for filled shapes: prayed beads and days.
  final Color goldFill;
  final Color border;
  final Color toggleOff;
  final Color danger;
  final Color onPrimary;

  /// Text on dark backgrounds that should sit back a little (about 75%).
  final Color onPrimaryMuted;

  /// Quiet fills on dark backgrounds (about 14%).
  final Color onPrimaryFaint;

  static const light = Palette(
    brightness: Brightness.light,
    canvas: Color(0xFFF6F1E9),
    surface: Color(0xFFFFFDF9),
    subtle: Color(0xFFEDE5D8),
    accentSoft: Color(0xFFF1E4CC),
    primary: Color(0xFF2C3A5A),
    primaryText: Color(0xFF2C3A5A),
    primaryDeep: Color(0xFF1D2740),
    ink: Color(0xFF1E2433),
    inkSecondary: Color(0xFF6B6559),
    accentText: Color(0xFF7E5F31),
    gold: Color(0xFFB08D57),
    goldFill: Color(0xFFB08D57),
    border: Color(0xFFE3DACB),
    toggleOff: Color(0xFFC9BEAC),
    danger: Color(0xFF9B3B2E),
    onPrimary: Color(0xFFFFFDF9),
    onPrimaryMuted: Color(0xC0FFFDF9),
    onPrimaryFaint: Color(0x24FFFDF9),
  );

  static const dark = Palette(
    brightness: Brightness.dark,
    canvas: Color(0xFF12151F),
    surface: Color(0xFF1B2030),
    subtle: Color(0xFF262C3E),
    accentSoft: Color(0xFF3A3226),
    primary: Color(0xFF3A4C7A),
    primaryText: Color(0xFFA9BCEB),
    primaryDeep: Color(0xFF0B0E16),
    ink: Color(0xFFF1EBDF),
    inkSecondary: Color(0xFFB4AC9E),
    accentText: Color(0xFFD4B27A),
    gold: Color(0xFFC9A86A),
    goldFill: Color(0xFF8C6A35),
    border: Color(0xFF2E3446),
    toggleOff: Color(0xFF4A5068),
    danger: Color(0xFFF09A8A),
    onPrimary: Color(0xFFF6F1E9),
    onPrimaryMuted: Color(0xC0F6F1E9),
    onPrimaryFaint: Color(0x24F6F1E9),
  );
}

/// The colors in use right now. The app sets [current] when light or dark
/// mode changes, then rebuilds every widget (see `ThemeModeScope` in main.dart).
abstract final class AppColors {
  static Palette current = Palette.light;

  static bool get isDark => current.brightness == Brightness.dark;

  static Color get canvas => current.canvas;
  static Color get surface => current.surface;
  static Color get subtle => current.subtle;
  static Color get accentSoft => current.accentSoft;
  static Color get primary => current.primary;
  static Color get primaryText => current.primaryText;
  static Color get primaryDeep => current.primaryDeep;
  static Color get ink => current.ink;
  static Color get inkSecondary => current.inkSecondary;
  static Color get accentText => current.accentText;
  static Color get gold => current.gold;
  static Color get goldFill => current.goldFill;
  static Color get border => current.border;
  static Color get toggleOff => current.toggleOff;
  static Color get danger => current.danger;
  static Color get onPrimary => current.onPrimary;
  static Color get onPrimaryMuted => current.onPrimaryMuted;
  static Color get onPrimaryFaint => current.onPrimaryFaint;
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
    Color? color,
    bool italic = false,
  }) =>
      TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        height: lineHeight == null ? null : lineHeight / size,
        fontWeight: weight,
        color: color ?? AppColors.ink,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      );

  static TextStyle sans(
    double size, {
    double? lineHeight,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: sansFamily,
        fontSize: size,
        height: lineHeight == null ? null : lineHeight / size,
        fontWeight: weight,
        color: color ?? AppColors.ink,
        letterSpacing: letterSpacing,
      );

  static TextStyle display({Color? color}) => serif(36, lineHeight: 42, color: color ?? AppColors.ink);
  static TextStyle title({Color? color}) => serif(28, lineHeight: 34, color: color ?? AppColors.ink);
  static TextStyle heading({Color? color}) =>
      sans(17, lineHeight: 24, weight: FontWeight.w600, color: color ?? AppColors.ink);
  static TextStyle body({Color? color}) => sans(15, lineHeight: 22, color: color ?? AppColors.ink);
  static TextStyle bodyStrong({Color? color}) =>
      sans(15, lineHeight: 22, weight: FontWeight.w500, color: color ?? AppColors.ink);
  static TextStyle small({Color? color}) => sans(13, lineHeight: 18, color: color ?? AppColors.inkSecondary);
  static TextStyle label({Color? color}) =>
      sans(16, lineHeight: 20, weight: FontWeight.w600, color: color ?? AppColors.ink);

  /// Use with an upper-cased string.
  static TextStyle overline({Color? color}) =>
      sans(11, lineHeight: 16, weight: FontWeight.w600, color: color ?? AppColors.inkSecondary, letterSpacing: 1.1);
}

ThemeData buildTheme(Palette p) {
  final base = ThemeData(useMaterial3: true, brightness: p.brightness);
  return base.copyWith(
    scaffoldBackgroundColor: p.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.light.primary,
      brightness: p.brightness,
      primary: p.primaryText,
      onPrimary: p.brightness == Brightness.dark ? p.canvas : p.onPrimary,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.inkSecondary,
      outline: p.border,
      error: p.danger,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: AppText.sansFamily,
      bodyColor: p.ink,
      displayColor: p.ink,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(p.brightness == Brightness.dark ? p.ink : p.surface),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.primary : p.toggleOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(backgroundColor: p.surface),
    timePickerTheme: TimePickerThemeData(backgroundColor: p.surface),
  );
}
