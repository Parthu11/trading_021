import 'package:material_ui/material_ui.dart';

abstract final class TradingColors {
  static const ink = Color(0xFF111C34);
  static const muted = Color(0xFF53627A);
  static const navy = Color(0xFF163B82);
  static const blue = Color(0xFF2355AD);
  static const background = Color(0xFFF6F8FC);
  static const line = Color(0xFFE2E8F2);
  static const blueWash = Color(0xFFEAF1FE);
  static const green = Color(0xFF087047);
  static const greenWash = Color(0xFFDCF5E9);
  static const red = Color(0xFFB02137);
  static const redWash = Color(0xFFFCE7EA);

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
    appBarTheme: const AppBarTheme(
      backgroundColor: TradingColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: TradingColors.ink,
      centerTitle: true,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      height: 68,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: TradingColors.blueWash,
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
