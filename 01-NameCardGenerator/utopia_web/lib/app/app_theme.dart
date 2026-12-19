// Translates Universal Design System tokens into the light and dark ThemeData used by UTOPIA.
import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class AppTheme {
  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: UdsColors.lightAction,
        scaffold: UdsColors.lightCanvas,
        surface: UdsColors.lightSurface,
        text: UdsColors.lightTextPrimary,
        secondaryText: UdsColors.lightTextSecondary,
        border: UdsColors.lightBorder,
        elevated: UdsColors.lightElevated,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: UdsColors.darkAction,
        scaffold: UdsColors.darkCanvas,
        surface: UdsColors.darkSurface,
        text: UdsColors.darkTextPrimary,
        secondaryText: UdsColors.darkTextSecondary,
        border: UdsColors.darkBorder,
        elevated: UdsColors.darkElevated,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color scaffold,
    required Color surface,
    required Color text,
    required Color secondaryText,
    required Color border,
    required Color elevated,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme.copyWith(
        primary: primary,
        onPrimary: brightness == Brightness.light
            ? Colors.white
            : const Color(0xFF102B2B),
        secondary: brightness == Brightness.light
            ? UdsColors.burntCopper
            : const Color(0xFFD99A78),
        surface: surface,
        outlineVariant: border,
      ),
      scaffoldBackgroundColor: scaffold,
      cardColor: surface,
      dividerColor: border,
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
            bodyColor: text,
            displayColor: text,
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: UdsSpacing.md,
          vertical: UdsSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(UdsRadius.sm),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(UdsRadius.sm),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(UdsRadius.sm),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[
        _UtopiaThemeExtras(
          secondaryText: secondaryText,
          border: border,
          elevated: elevated,
        ),
      ],
    );
  }
}

@immutable
class _UtopiaThemeExtras extends ThemeExtension<_UtopiaThemeExtras> {
  const _UtopiaThemeExtras({
    required this.secondaryText,
    required this.border,
    required this.elevated,
  });

  final Color secondaryText;
  final Color border;
  final Color elevated;

  @override
  _UtopiaThemeExtras copyWith({
    Color? secondaryText,
    Color? border,
    Color? elevated,
  }) {
    return _UtopiaThemeExtras(
      secondaryText: secondaryText ?? this.secondaryText,
      border: border ?? this.border,
      elevated: elevated ?? this.elevated,
    );
  }

  @override
  _UtopiaThemeExtras lerp(
    covariant ThemeExtension<_UtopiaThemeExtras>? other,
    double t,
  ) {
    if (other is! _UtopiaThemeExtras) return this;
    return _UtopiaThemeExtras(
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      border: Color.lerp(border, other.border, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
    );
  }
}
