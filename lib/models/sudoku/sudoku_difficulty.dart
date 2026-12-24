/// Niveaux de difficulté du Sudoku, calibrés (pour cette v0.1) par le
/// nombre d'indices restants dans la grille de départ. C'est une
/// approximation simple et couramment utilisée : la vraie difficulté
/// dépend aussi des techniques de déduction nécessaires (paires cachées,
/// X-wing...), une nuance qu'on pourra affiner plus tard si besoin.
enum SudokuDifficulty {
  easy,
  medium,
  hard,
  expert;

  /// Nombre d'indices (cases pré-remplies) visés à la génération.
  /// Une grille standard compte 81 cases.
  int get targetClueCount {
    switch (this) {
      case SudokuDifficulty.easy:
        return 42;
      case SudokuDifficulty.medium:
        return 34;
      case SudokuDifficulty.hard:
        return 28;
      case SudokuDifficulty.expert:
        return 24;
    }
  }

  /// Score de base attribué à la réussite d'une grille de ce niveau,
  /// avant bonus de rapidité et pénalités d'erreurs. Voir
  /// [SudokuGameController.computeFinalScore].
  int get baseScore {
    switch (this) {
      case SudokuDifficulty.easy:
        return 200;
      case SudokuDifficulty.medium:
        return 400;
      case SudokuDifficulty.hard:
        return 650;
      case SudokuDifficulty.expert:
        return 1000;
    }
  }

  String get translationKey => 'sudoku.difficulty_$name';
  String get storageKey => name;

  static SudokuDifficulty fromStorageKey(String? key) {
    return SudokuDifficulty.values.firstWhere(
      (d) => d.storageKey == key,
      orElse: () => SudokuDifficulty.medium,
    );
  }
}
