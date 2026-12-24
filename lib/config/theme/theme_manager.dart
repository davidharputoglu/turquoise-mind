import 'package:flutter/material.dart';
import '../../models/color_palette.dart';
import '../../services/local_storage_service.dart';
import 'app_themes.dart';
import 'theme_type.dart';

class ThemeManager extends ChangeNotifier {
  static const String _prefsKey = 'selected_theme_type';
  final LocalStorageService _storage = LocalStorageService();
  AppThemeType _currentType = AppThemeType.turquoise;
  ColorPalette? _customPalette;
  AppThemeType get currentType => _currentType;
  ColorPalette? get customPalette => _customPalette;
  ThemeData get currentThemeData =>
      AppThemes.themeFor(_currentType, customPalette: _customPalette);

  Future<void> init() async {
    _currentType = AppThemeType.fromStorageKey(await _storage.readString(_prefsKey));
    final j = await _storage.readCustomThemeJson();
    if (j != null) _customPalette = ColorPalette.fromJson(j);
  }
  Future<void> setThemeType(AppThemeType type) async {
    if (type == AppThemeType.custom && _customPalette == null)
      _customPalette = AppThemes.turquoisePalette;
    _currentType = type;
    await _storage.writeString(_prefsKey, type.storageKey);
    notifyListeners();
  }
  Future<void> setCustomPalette(ColorPalette palette) async {
    _customPalette = palette;
    _currentType = AppThemeType.custom;
    await _storage.writeCustomThemeJson(palette.toJson());
    await _storage.writeString(_prefsKey, AppThemeType.custom.storageKey);
    notifyListeners();
  }
}
