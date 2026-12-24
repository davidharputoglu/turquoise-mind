import 'package:flutter/foundation.dart';
import '../../models/built_in_translation_provider.dart';
import '../../models/custom_translation_provider.dart';
import '../../services/azure_translation_service.dart';
import '../../services/custom_translation_service.dart';
import '../../services/deepl_translation_service.dart';
import '../../services/deepseek_translation_service.dart';
import '../../services/gemini_translation_service.dart';
import '../../services/google_translation_service.dart';
import '../../services/local_storage_service.dart';
import '../../services/mistral_translation_service.dart';
import '../../services/qwen_translation_service.dart';
import '../../services/yandex_translation_service.dart';

/// Gère la traduction optionnelle vers le turc avant translitération en
/// runes. Désactivée par défaut. Le joueur choisit librement son
/// fournisseur (8 intégrés, ou autant de fournisseurs personnalisés
/// qu'il veut) et fournit sa propre clé API.
class TranslationManager extends ChangeNotifier {
  static const String _enabledKey = 'translation_enabled';
  static const String _selectedBuiltInKey = 'selected_builtin';
  static const String _selectedCustomIdKey = 'selected_custom_id';

  final LocalStorageService _storage = LocalStorageService();

  bool _enabled = false;
  BuiltInTranslationProvider? _selectedBuiltIn;
  final Map<String, String> _builtInApiKeys = {};
  String _yandexFolderId = '';
  List<CustomTranslationProvider> _customProviders = [];
  String? _selectedCustomId;

  bool get enabled => _enabled;
  BuiltInTranslationProvider? get selectedBuiltIn => _selectedBuiltIn;
  String? get selectedCustomId => _selectedCustomId;
  List<CustomTranslationProvider> get customProviders =>
      List.unmodifiable(_customProviders);
  String get yandexFolderId => _yandexFolderId;

  String apiKeyFor(BuiltInTranslationProvider provider) =>
      _builtInApiKeys[provider.storageKey] ?? '';

  CustomTranslationProvider? _findCustomById(String? id) {
    if (id == null) return null;
    for (final p in _customProviders) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool get isConfigured {
    if (_selectedCustomId != null) {
      final provider = _findCustomById(_selectedCustomId);
      return provider != null && provider.apiKey.trim().isNotEmpty;
    }
    if (_selectedBuiltIn == null) return false;
    final hasKey = apiKeyFor(_selectedBuiltIn!).trim().isNotEmpty;
    if (_selectedBuiltIn!.requiresFolderId) {
      return hasKey && _yandexFolderId.trim().isNotEmpty;
    }
    return hasKey;
  }

  Future<void> init() async {
    _enabled = (await _storage.readString(_enabledKey)) == 'true';
    _selectedBuiltIn = BuiltInTranslationProvider.fromStorageKey(
      await _storage.readString(_selectedBuiltInKey),
    );
    _selectedCustomId = await _storage.readString(_selectedCustomIdKey);

    final settings = await _storage.readTranslationSettingsJson();
    if (settings != null) {
      final keys = settings['builtInApiKeys'];
      if (keys is Map) {
        _builtInApiKeys.addAll(keys.map((k, v) => MapEntry('$k', '$v')));
      }
      _yandexFolderId = settings['yandexFolderId'] as String? ?? '';
      final customList = settings['customProviders'];
      if (customList is List) {
        _customProviders = customList
            .map((e) => CustomTranslationProvider.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    await _storage.writeString(_enabledKey, value.toString());
    notifyListeners();
  }

  Future<void> selectBuiltIn(BuiltInTranslationProvider provider) async {
    _selectedBuiltIn = provider;
    _selectedCustomId = null;
    await _storage.writeString(_selectedBuiltInKey, provider.storageKey);
    await _storage.writeString(_selectedCustomIdKey, '');
    notifyListeners();
  }

  Future<void> selectCustom(String id) async {
    _selectedCustomId = id;
    _selectedBuiltIn = null;
    await _storage.writeString(_selectedCustomIdKey, id);
    await _storage.writeString(_selectedBuiltInKey, '');
    notifyListeners();
  }

  Future<void> setApiKeyFor(BuiltInTranslationProvider provider, String key) async {
    _builtInApiKeys[provider.storageKey] = key.trim();
    await _persist();
    notifyListeners();
  }

  Future<void> setYandexFolderId(String folderId) async {
    _yandexFolderId = folderId.trim();
    await _persist();
    notifyListeners();
  }

  Future<void> addOrUpdateCustomProvider(CustomTranslationProvider provider) async {
    final index = _customProviders.indexWhere((p) => p.id == provider.id);
    if (index >= 0) {
      _customProviders[index] = provider;
    } else {
      _customProviders.add(provider);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> removeCustomProvider(String id) async {
    _customProviders.removeWhere((p) => p.id == id);
    if (_selectedCustomId == id) {
      _selectedCustomId = null;
      await _storage.writeString(_selectedCustomIdKey, '');
    }
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.writeTranslationSettingsJson({
      'builtInApiKeys': _builtInApiKeys,
      'yandexFolderId': _yandexFolderId,
      'customProviders': _customProviders.map((p) => p.toJson()).toList(),
    });
  }

  /// Traduit [text] vers le turc avec le fournisseur sélectionné.
  /// Retourne `null` si désactivé, mal configuré, ou en cas d'échec.
  Future<String?> translateToTurkish(String text) async {
    if (!_enabled || !isConfigured) return null;

    if (_selectedCustomId != null) {
      final provider = _findCustomById(_selectedCustomId);
      if (provider == null) return null;
      return CustomTranslationService.translateToTurkish(text, provider);
    }

    switch (_selectedBuiltIn) {
      case BuiltInTranslationProvider.azure:
        return AzureTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.azure),
        );
      case BuiltInTranslationProvider.google:
        return GoogleTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.google),
        );
      case BuiltInTranslationProvider.deepl:
        return DeeplTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.deepl),
        );
      case BuiltInTranslationProvider.yandex:
        return YandexTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.yandex),
          folderId: _yandexFolderId,
        );
      case BuiltInTranslationProvider.gemini:
        return GeminiTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.gemini),
        );
      case BuiltInTranslationProvider.mistral:
        return MistralTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.mistral),
        );
      case BuiltInTranslationProvider.deepseek:
        return DeepSeekTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.deepseek),
        );
      case BuiltInTranslationProvider.qwen:
        return QwenTranslationService.translateToTurkish(
          text,
          apiKey: apiKeyFor(BuiltInTranslationProvider.qwen),
        );
      case null:
        return null;
    }
  }
}
