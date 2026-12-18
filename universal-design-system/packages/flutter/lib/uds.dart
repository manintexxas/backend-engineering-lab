import 'package:flutter/material.dart';

/// Universal Design System foundation for Flutter.
/// Keep values aligned with canonical JSON files under core/.
abstract final class UdsColors {
  // Brand primitives
  static const petrolTeal = Color(0xFF164A4A);
  static const graphite = Color(0xFF303438);
  static const burntCopper = Color(0xFFB56843);

  // Light theme semantic colors
  static const lightCanvas = Color(0xFFF5F5F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightElevated = Color(0xFFF9F9FB);
  static const lightTextPrimary = Color(0xFF171B1F);
  static const lightTextSecondary = Color(0xFF535C63);
  static const lightBorder = Color(0xFFE5E7EB);
  static const lightAction = Color(0xFF164A4A);

  // Dark theme semantic colors
  static const darkCanvas = Color(0xFF111719);
  static const darkSurface = Color(0xFF192124);
  static const darkElevated = Color(0xFF222C30);
  static const darkTextPrimary = Color(0xFFEDF2F2);
  static const darkTextSecondary = Color(0xFFB4C0C1);
  static const darkBorder = Color(0xFF2B383B);
  static const darkAction = Color(0xFF78B8B3);
}

abstract final class UdsSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const xxxl = 64.0;
}

abstract final class UdsRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const pill = 9999.0;
}

abstract final class UdsMotion {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 320);
  static const fastCurve = Curves.easeOut;
  static const normalCurve = Curves.easeInOut;
  static const slowCurve = Curves.easeOutCubic;
}

abstract final class UdsTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: UdsColors.petrolTeal,
      onPrimary: Colors.white,
      secondary: UdsColors.burntCopper,
      surface: UdsColors.lightSurface,
      error: Color(0xFFB91C1C),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: UdsColors.lightCanvas,
      dividerColor: UdsColors.lightBorder,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 24, height: 32 / 24, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400),
        bodySmall: TextStyle(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400),
        labelSmall: TextStyle(fontSize: 11, height: 16 / 11, fontWeight: FontWeight.w500),
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: Color(0xFF78B8B3),
      onPrimary: Color(0xFF102B2B),
      secondary: Color(0xFFD99A78),
      surface: UdsColors.darkSurface,
      error: Color(0xFFF87171),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: UdsColors.darkCanvas,
      dividerColor: UdsColors.darkBorder,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 24, height: 32 / 24, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400),
        bodySmall: TextStyle(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400),
        labelSmall: TextStyle(fontSize: 11, height: 16 / 11, fontWeight: FontWeight.w500),
      ),
    );
  }
}
