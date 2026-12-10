import 'package:flutter/material.dart';

/// Each appearance is a distinct palette, not the device's current theme.
enum FinanceAppearance { light, dark, warm, lavender }

extension FinanceAppearanceLabel on FinanceAppearance {
  String get label => switch (this) {
    FinanceAppearance.light => 'Light — Fresh Mint',
    FinanceAppearance.dark => 'Dark — Midnight Teal',
    FinanceAppearance.warm => 'Warm — Sand & Sage',
    FinanceAppearance.lavender => 'Lavender — Soft Bloom',
  };
}

abstract final class FinancePalette {
  static const mint = Color(0xFF23AA91);
  static const teal = Color(0xFF147D78);
  static const midnight = Color(0xFF14343A);
  static const cream = Color(0xFFF0F5F1);
  static const amber = Color(0xFFF3AC54);
  static const coral = Color(0xFFDC6B68);
  static const positive = Color(0xFF3BE1A3);
  static const negative = Color(0xFFFF8A83);
  static const neutral = Color(0xFFD9E9F2);

  static Color accent(FinanceAppearance appearance) => switch (appearance) {
    FinanceAppearance.light => const Color(0xFF087B6A),
    FinanceAppearance.dark => const Color(0xFF5AD7C0),
    FinanceAppearance.warm => const Color(0xFFA27446),
    FinanceAppearance.lavender => const Color(0xFF8256C1),
  };

  static Color accentSurface(FinanceAppearance appearance) =>
      switch (appearance) {
        FinanceAppearance.light => const Color(0xFFE2F3EC),
        FinanceAppearance.dark => const Color(0xFF1D363C),
        FinanceAppearance.warm => const Color(0xFFF2E4D0),
        FinanceAppearance.lavender => const Color(0xFFEEE5FA),
      };

  static Color progressTrack(FinanceAppearance appearance) =>
      switch (appearance) {
        FinanceAppearance.light => const Color(0xFFD6E5DE),
        FinanceAppearance.dark => const Color(0xFF2C484C),
        FinanceAppearance.warm => const Color(0xFFE7D8C3),
        FinanceAppearance.lavender => const Color(0xFFE1D6F0),
      };
}

abstract final class FinanceTheme {
  static ThemeData light() => forAppearance(FinanceAppearance.light);
  static ThemeData dark() => forAppearance(FinanceAppearance.dark);
  static ThemeData warm() => forAppearance(FinanceAppearance.warm);
  static ThemeData lavender() => forAppearance(FinanceAppearance.lavender);

  static ThemeData forAppearance(FinanceAppearance appearance) {
    final dark = appearance == FinanceAppearance.dark;
    final primary = switch (appearance) {
      FinanceAppearance.light => const Color(0xFF087B6A),
      FinanceAppearance.dark => const Color(0xFF21A993),
      FinanceAppearance.warm => const Color(0xFF95633F),
      FinanceAppearance.lavender => const Color(0xFF7658B6),
    };
    final background = switch (appearance) {
      FinanceAppearance.light => const Color(0xFFEDF4F0),
      FinanceAppearance.dark => const Color(0xFF101D21),
      FinanceAppearance.warm => const Color(0xFFF5EDE1),
      FinanceAppearance.lavender => const Color(0xFFF1EDFA),
    };
    final surface = switch (appearance) {
      FinanceAppearance.light => Colors.white,
      FinanceAppearance.dark => const Color(0xFF1C3034),
      FinanceAppearance.warm => const Color(0xFFFFFAF2),
      FinanceAppearance.lavender => Colors.white,
    };
    final fill = switch (appearance) {
      FinanceAppearance.light => const Color(0xFFE0F1E9),
      FinanceAppearance.dark => const Color(0xFF21383C),
      FinanceAppearance.warm => const Color(0xFFF1E4D1),
      FinanceAppearance.lavender => const Color(0xFFEAE2F8),
    };
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: primary,
      surface: surface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: primary.withValues(alpha: .16),
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11)),
      ),
    );
  }
}
