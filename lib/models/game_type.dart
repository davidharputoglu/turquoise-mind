/// Les 3 modes de jeu proposés dans le menu principal de TurquoiseMind.
enum GameType {
  sudoku,
  crossword,
  mahjong;

  /// Clé de traduction i18n (voir assets/l10n/*.json, section "main_menu").
  String get translationKey => 'main_menu.$name';

  /// Icône Material représentative, utilisée en attendant des icônes
  /// personnalisées dédiées à chaque jeu.
  String get iconAsset => 'assets/images/icons/$name.png';
}
