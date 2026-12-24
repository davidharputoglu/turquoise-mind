import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../models/app_locale.dart';
import '../../services/local_storage_service.dart';

/// Gère la langue active de l'application : chargement du JSON
/// correspondant, traduction par clé pointée avec interpolation
/// d'arguments, et persistance du choix du joueur.
class LocalizationManager extends ChangeNotifier {
  static const String _prefsKey = 'selected_locale';
  final LocalStorageService _storage = LocalStorageService();
  AppLocale _currentLocale = AppLocale.fallback;
  Map<String, dynamic> _strings = {};
  AppLocale get currentLocale => _currentLocale;

  Future<void> init() async {
    final saved = await _storage.readString(_prefsKey);
    _currentLocale = AppLocale.fromCode(saved);
    await _loadStrings(_currentLocale);
  }

  Future<void> _loadStrings(AppLocale locale) async {
    try {
      final raw = await rootBundle.loadString('assets/l10n/${locale.code}.json');
      _strings = _flatten(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      if (locale != AppLocale.fallback) await _loadStrings(AppLocale.fallback);
    }
  }

  Map<String, dynamic> _flatten(Map<String, dynamic> m, [String prefix = '']) {
    final result = <String, dynamic>{};
    for (final e in m.entries) {
      final key = prefix.isEmpty ? e.key : '$prefix.${e.key}';
      if (e.value is Map<String, dynamic>) {
        result.addAll(_flatten(e.value as Map<String, dynamic>, key));
      } else {
        result[key] = e.value;
      }
    }
    return result;
  }

  Future<void> setLocale(AppLocale locale) async {
    _currentLocale = locale;
    await _loadStrings(locale);
    await _storage.writeString(_prefsKey, locale.code);
    notifyListeners();
  }

  /// Traduit [key] (notation pointée, ex. "theme.turquoise"). Si la clé
  /// est introuvable, retourne la clé elle-même plutôt que de planter —
  /// visible en développement, jamais de crash en production.
  String t(String key, {Map<String, String>? args}) {
    String value = _strings[key]?.toString() ?? key;
    if (args != null) {
      for (final e in args.entries) {
        value = value.replaceAll('{${e.key}}', e.value);
      }
    }
    return value;
  }
}
