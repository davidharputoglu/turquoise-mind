/// Fournisseurs de traduction intégrés nativement à TurquoiseMind.
/// `custom` n'est pas ici : voir CustomTranslationProvider pour les
/// configurations définies librement par le joueur.
enum BuiltInTranslationProvider {
  azure, google, deepl, yandex, gemini, mistral, deepseek, qwen;

  String get displayName {
    switch (this) {
      case BuiltInTranslationProvider.azure: return 'Microsoft Azure Translator';
      case BuiltInTranslationProvider.google: return 'Google Cloud Translate';
      case BuiltInTranslationProvider.deepl: return 'DeepL';
      case BuiltInTranslationProvider.yandex: return 'Yandex Cloud Translate';
      case BuiltInTranslationProvider.gemini: return 'Google Gemini (IA)';
      case BuiltInTranslationProvider.mistral: return 'Mistral AI';
      case BuiltInTranslationProvider.deepseek: return 'DeepSeek (IA)';
      case BuiltInTranslationProvider.qwen: return 'Qwen — Alibaba (IA)';
    }
  }

  String get freeTierDescription {
    switch (this) {
      case BuiltInTranslationProvider.azure:
        return '2 000 000 caractères / mois, gratuit en continu';
      case BuiltInTranslationProvider.google:
        return '500 000 caractères / mois, gratuit en continu';
      case BuiltInTranslationProvider.deepl:
        return '500 000 caractères / mois, gratuit (clé finissant par ":fx")';
      case BuiltInTranslationProvider.yandex:
        return 'Crédit d\'essai à l\'inscription (~60 jours), puis payant';
      case BuiltInTranslationProvider.gemini:
        return '~1 500 requêtes / jour, gratuit en continu, sans carte bancaire';
      case BuiltInTranslationProvider.mistral:
        return 'Jusqu\'à 1 milliard de tokens / mois, gratuit en continu';
      case BuiltInTranslationProvider.deepseek:
        return '5 millions de tokens à l\'inscription, 30 jours puis payant';
      case BuiltInTranslationProvider.qwen:
        return '~70 millions de tokens à l\'inscription, 90 jours puis payant';
    }
  }

  String get setupUrl {
    switch (this) {
      case BuiltInTranslationProvider.azure:
        return 'https://azure.microsoft.com/products/ai-services/ai-translator';
      case BuiltInTranslationProvider.google:
        return 'https://cloud.google.com/translate/docs/setup';
      case BuiltInTranslationProvider.deepl:
        return 'https://www.deepl.com/pro-api';
      case BuiltInTranslationProvider.yandex:
        return 'https://yandex.cloud/en/docs/translate/quickstart';
      case BuiltInTranslationProvider.gemini:
        return 'https://ai.google.dev/gemini-api/docs/api-key';
      case BuiltInTranslationProvider.mistral:
        return 'https://docs.mistral.ai/getting-started/quickstarts/studio/activate-and-generate-api-key';
      case BuiltInTranslationProvider.deepseek:
        return 'https://platform.deepseek.com/api_keys';
      case BuiltInTranslationProvider.qwen:
        return 'https://www.alibabacloud.com/help/en/model-studio/first-api-call-to-qwen';
    }
  }

  bool get requiresFolderId => this == BuiltInTranslationProvider.yandex;

  bool get hasTimeLimitedFreeTrial =>
      this == BuiltInTranslationProvider.yandex ||
      this == BuiltInTranslationProvider.deepseek ||
      this == BuiltInTranslationProvider.qwen;

  bool get isConversationalAi =>
      this == BuiltInTranslationProvider.gemini ||
      this == BuiltInTranslationProvider.mistral ||
      this == BuiltInTranslationProvider.deepseek ||
      this == BuiltInTranslationProvider.qwen;

  bool get hasRegionalAccessCaveat => this == BuiltInTranslationProvider.qwen;

  String get storageKey => name;

  static BuiltInTranslationProvider? fromStorageKey(String? key) {
    if (key == null) return null;
    for (final p in BuiltInTranslationProvider.values) {
      if (p.storageKey == key) return p;
    }
    return null;
  }
}
