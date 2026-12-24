import 'package:flutter/material.dart';
class ColorPalette {
  final Color primary, primaryDark, primaryLight, accent, background,
      surface, textPrimary, textSecondary, success, error, border;
  const ColorPalette({required this.primary, required this.primaryDark,
      required this.primaryLight, required this.accent, required this.background,
      required this.surface, required this.textPrimary, required this.textSecondary,
      required this.success, required this.error, required this.border});
  Map<String, dynamic> toJson() => {
    'primary': _h(primary), 'primaryDark': _h(primaryDark),
    'primaryLight': _h(primaryLight), 'accent': _h(accent),
    'background': _h(background), 'surface': _h(surface),
    'textPrimary': _h(textPrimary), 'textSecondary': _h(textSecondary),
    'success': _h(success), 'error': _h(error), 'border': _h(border),
  };
  factory ColorPalette.fromJson(Map<String, dynamic> j) => ColorPalette(
    primary: _c(j['primary']), primaryDark: _c(j['primaryDark']),
    primaryLight: _c(j['primaryLight']), accent: _c(j['accent']),
    background: _c(j['background']), surface: _c(j['surface']),
    textPrimary: _c(j['textPrimary']), textSecondary: _c(j['textSecondary']),
    success: _c(j['success']), error: _c(j['error']), border: _c(j['border']),
  );
  factory ColorPalette.fromSeed(Color seed, {Brightness brightness = Brightness.light}) {
    final hsl = HSLColor.fromColor(seed);
    final isDark = brightness == Brightness.dark;
    Color shade(double d) => hsl.withLightness((hsl.lightness + d).clamp(0.0, 1.0)).toColor();
    final accent = HSLColor.fromAHSL(1, (hsl.hue + 150) % 360,
        hsl.saturation.clamp(0.45, 0.85), 0.55).toColor();
    return ColorPalette(
      primary: seed, primaryDark: shade(isDark ? 0.12 : -0.15),
      primaryLight: shade(isDark ? -0.12 : 0.22), accent: accent,
      background: isDark ? const Color(0xFF121212) : const Color(0xFFF7F9F9),
      surface: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF),
      textPrimary: isDark ? const Color(0xFFF2F2F2) : const Color(0xFF1A1A1A),
      textSecondary: isDark ? const Color(0xFFB0B0B0) : const Color(0xFF5B5B5B),
      success: const Color(0xFF22C55E), error: const Color(0xFFEF4444),
      border: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE0E0E0),
    );
  }
  static String _h(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  static Color _c(String hex) =>
      Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
}
