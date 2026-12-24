enum AppThemeType {
  turquoise, dark, amoled, custom;

  String get label {
    switch (this) {
      case AppThemeType.turquoise: return 'Turquoise';
      case AppThemeType.dark: return 'Sombre';
      case AppThemeType.amoled: return 'Noir AMOLED';
      case AppThemeType.custom: return 'Personnalisé';
    }
  }

  String get translationKey => 'theme.$name';
  String get storageKey => name;

  static AppThemeType fromStorageKey(String? key) =>
      AppThemeType.values.firstWhere(
        (e) => e.storageKey == key,
        orElse: () => AppThemeType.turquoise,
      );
}
