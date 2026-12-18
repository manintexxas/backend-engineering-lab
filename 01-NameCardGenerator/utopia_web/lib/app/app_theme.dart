import 'package:flutter/material.dart';

class AppTheme {
  static const Color _lightPrimary = Color(0xFF164A4A);
  static const Color _darkPrimary = Color(0xFF78B8B3);

  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: _lightPrimary,
        scaffold: const Color(0xFFF5F5F7),
        surface: const Color(0xFFFFFFFF),
        text: const Color(0xFF171B1F),
        secondaryText: const Color(0xFF535C63),
        border: const Color(0xFFE5E7EB),
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: _darkPrimary,
        scaffold: const Color(0xFF111719),
        surface: const Color(0xFF192124),
        text: const Color(0xFFEDF2F2),
        secondaryText: const Color(0xFFB4C0C1),
        border: const Color(0xFF2B383B),
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color scaffold,
    required Color surface,
    required Color text,
    required Color secondaryText,
    required Color border,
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
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[
        _UtopiaThemeExtras(
          secondaryText: secondaryText,
          border: border,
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
  });

  final Color secondaryText;
  final Color border;

  @override
  _UtopiaThemeExtras copyWith({Color? secondaryText, Color? border}) {
    return _UtopiaThemeExtras(
      secondaryText: secondaryText ?? this.secondaryText,
      border: border ?? this.border,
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
    );
  }
}
