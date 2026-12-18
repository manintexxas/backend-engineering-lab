import 'package:flutter/material.dart';
import 'package:universal_design_system/uds.dart';

class AppTheme {
  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: const Color(0xFF0F5C5E),
        scaffold: const Color(0xFFF5F7F7),
        surface: const Color(0xFFFFFFFF),
        text: const Color(0xFF11181C),
        secondaryText: const Color(0xFF64748B),
        border: const Color(0xFFE2E8E8),
        elevated: const Color(0xFFF8FAFA),
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: const Color(0xFF2DD4BF),
        scaffold: const Color(0xFF090D0E),
        surface: const Color(0xFF101517),
        text: const Color(0xFFF1F5F9),
        secondaryText: const Color(0xFF94A3B8),
        border: const Color(0xFF1E292B),
        elevated: const Color(0xFF151D20),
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
      fontFamily: 'Inter',
      fontFamilyFallback: const [
        '-apple-system',
        'BlinkMacSystemFont',
        'Segoe UI',
        'Arial',
      ],
      colorScheme: scheme.copyWith(
        primary: primary,
        onPrimary: brightness == Brightness.light
            ? Colors.white
            : const Color(0xFF102B2B),
        secondary: brightness == Brightness.light
            ? const Color(0xFF0F5C5E)
            : const Color(0xFF2DD4BF),
        surface: surface,
        onSurface: text,
        onSurfaceVariant: secondaryText,
        outlineVariant: border,
      ),
      scaffoldBackgroundColor: scaffold,
      cardColor: surface,
      dividerColor: border,
      textTheme: ThemeData(
        brightness: brightness,
        fontFamily: 'Inter',
        fontFamilyFallback: const [
          '-apple-system',
          'BlinkMacSystemFont',
          'Segoe UI',
          'Arial',
        ],
      ).textTheme.apply(
            fontFamily: 'Inter',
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
    covariant _UtopiaThemeExtras? other,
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
