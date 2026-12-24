import 'package:flutter/material.dart';
import '../../models/color_palette.dart';
import 'theme_type.dart';

class GameColors extends ThemeExtension<GameColors> {
  final Color activeCell, success, gridBorder, textSecondary;
  const GameColors({required this.activeCell, required this.success,
      required this.gridBorder, required this.textSecondary});
  @override
  GameColors copyWith({Color? activeCell, Color? success, Color? gridBorder, Color? textSecondary}) =>
      GameColors(activeCell: activeCell ?? this.activeCell, success: success ?? this.success,
          gridBorder: gridBorder ?? this.gridBorder, textSecondary: textSecondary ?? this.textSecondary);
  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) {
    if (other is! GameColors) return this;
    return GameColors(
      activeCell: Color.lerp(activeCell, other.activeCell, t)!,
      success: Color.lerp(success, other.success, t)!,
      gridBorder: Color.lerp(gridBorder, other.gridBorder, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
    );
  }
}

class AppThemes {
  AppThemes._();

  static const ColorPalette turquoisePalette = ColorPalette(
    primary: Color(0xFF14B8A6), primaryDark: Color(0xFF0F766E),
    primaryLight: Color(0xFF5EEAD4), accent: Color(0xFFF59E0B),
    background: Color(0xFFF7FAFA), surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0F2E2C), textSecondary: Color(0xFF5B7A77),
    success: Color(0xFF22C55E), error: Color(0xFFEF4444), border: Color(0xFFD7ECE9),
  );
  static const ColorPalette darkPalette = ColorPalette(
    primary: Color(0xFF2DD4BF), primaryDark: Color(0xFF14B8A6),
    primaryLight: Color(0xFF99F6E4), accent: Color(0xFFFBBF24),
    background: Color(0xFF121A1A), surface: Color(0xFF1C2928),
    textPrimary: Color(0xFFE5F5F3), textSecondary: Color(0xFF9FBFBC),
    success: Color(0xFF4ADE80), error: Color(0xFFF87171), border: Color(0xFF2C3D3B),
  );
  static const ColorPalette amoledPalette = ColorPalette(
    primary: Color(0xFF26E5C9), primaryDark: Color(0xFF14B8A6),
    primaryLight: Color(0xFF8FFFE8), accent: Color(0xFFFFC93C),
    background: Color(0xFF000000), surface: Color(0xFF0A0A0A),
    textPrimary: Color(0xFFFFFFFF), textSecondary: Color(0xFF7A9C99),
    success: Color(0xFF4ADE80), error: Color(0xFFFF6B6B), border: Color(0xFF1A1A1A),
  );

  static ThemeData buildThemeData(ColorPalette p, {required Brightness brightness}) {
    final onPrimary = brightness == Brightness.dark ? Colors.black : Colors.white;
    final colorScheme = ColorScheme(
      brightness: brightness, primary: p.primary, onPrimary: onPrimary,
      secondary: p.accent, onSecondary: Colors.black,
      error: p.error, onError: Colors.white,
      surface: p.surface, onSurface: p.textPrimary,
    );
    return ThemeData(
      useMaterial3: true, brightness: brightness, colorScheme: colorScheme,
      scaffoldBackgroundColor: p.background, primaryColor: p.primary,
      appBarTheme: AppBarTheme(backgroundColor: p.primary, foregroundColor: onPrimary, elevation: 0),
      cardColor: p.surface, dividerColor: p.border,
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: p.textPrimary, displayColor: p.textPrimary),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary, foregroundColor: onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: p.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.border),
        ),
      ),
      extensions: [GameColors(activeCell: p.accent, success: p.success,
          gridBorder: p.border, textSecondary: p.textSecondary)],
    );
  }

  static ThemeData _seedTheme(Color seed, {bool dark = false}) {
    final brightness = dark ? Brightness.dark : Brightness.light;
    return buildThemeData(
      ColorPalette.fromSeed(seed, brightness: brightness),
      brightness: brightness,
    );
  }

  static ThemeData themeFor(AppThemeType type, {ColorPalette? customPalette}) {
    switch (type) {
      case AppThemeType.turquoise: return buildThemeData(turquoisePalette, brightness: Brightness.light);
      case AppThemeType.aquamarine: return _seedTheme(const Color(0xFF0EA5C6));
      case AppThemeType.emerald: return _seedTheme(const Color(0xFF059669));
      case AppThemeType.amethyst: return _seedTheme(const Color(0xFF7C3AED));
      case AppThemeType.ruby: return _seedTheme(const Color(0xFFDC2626));
      case AppThemeType.sapphire: return _seedTheme(const Color(0xFF2563EB));
      case AppThemeType.topaz: return _seedTheme(const Color(0xFFD97706));
      case AppThemeType.onyx: return _seedTheme(const Color(0xFF52525B), dark: true);
      case AppThemeType.dark: return buildThemeData(darkPalette, brightness: Brightness.dark);
      case AppThemeType.amoled: return buildThemeData(amoledPalette, brightness: Brightness.dark);
      case AppThemeType.custom:
        final p = customPalette ?? turquoisePalette;
        final b = p.background.computeLuminance() < 0.5 ? Brightness.dark : Brightness.light;
        return buildThemeData(p, brightness: b);
    }
  }
}
