import 'package:material_ui/material_ui.dart';

abstract final class TradingColors {
  static const ink = Color(0xFF10182B);
  static const muted = Color(0xFF46536A);
  static const navy = Color(0xFF163C8B);
  static const blue = Color(0xFF153DC2);
  static const background = Color(0xFFF8F9FB);
  static const line = Color(0xFFE3E7ED);
  static const blueWash = Color(0xFFE8EFFC);
  static const neutralWash = Color(0xFFF0F2F6);
  static const green = Color(0xFF00743D);
  static const greenWash = Color(0xFFDDF7E7);
  static const red = Color(0xFFB61E32);
  static const redWash = Color(0xFFFDE8EB);

  static Color movement(int value) => switch (value) {
    > 0 => green,
    < 0 => red,
    _ => muted,
  };
}

ThemeData tradingTheme() {
  final colors = ColorScheme.fromSeed(seedColor: TradingColors.blue).copyWith(
    primary: TradingColors.navy,
    onSurface: TradingColors.ink,
    onSurfaceVariant: TradingColors.muted,
    surface: Colors.white,
    outline: const Color(0xFF8592A8),
    outlineVariant: TradingColors.line,
    error: TradingColors.red,
  );
  final base = ThemeData(colorScheme: colors);
  return base.copyWith(
    scaffoldBackgroundColor: TradingColors.background,
    textTheme: base.textTheme.apply(
      bodyColor: TradingColors.ink,
      displayColor: TradingColors.ink,
    ),
    appBarTheme: AppBarTheme(
      toolbarHeight: 56,
      backgroundColor: TradingColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: TradingColors.ink,
      centerTitle: true,
      scrolledUnderElevation: 0,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        color: TradingColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.45,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 62,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 23,
          color: states.contains(WidgetState.selected)
              ? TradingColors.blue
              : TradingColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? TradingColors.blue
              : TradingColors.ink,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          letterSpacing: 0,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(color: TradingColors.line, space: 1),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

const numberStyle = TextStyle(
  fontFeatures: [FontFeature.tabularFigures()],
  fontWeight: FontWeight.w700,
);
