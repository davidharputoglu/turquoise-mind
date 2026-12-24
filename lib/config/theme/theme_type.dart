enum AppThemeType {
  turquoise, aquamarine, emerald, amethyst, ruby, sapphire, topaz, onyx,
  dark, amoled, custom;

  String get translationKey => 'theme.$name';
  String get storageKey => name;

  static AppThemeType fromStorageKey(String? key) =>
      AppThemeType.values.firstWhere(
        (e) => e.storageKey == key,
        orElse: () => AppThemeType.turquoise,
      );
}
