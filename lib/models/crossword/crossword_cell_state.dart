/// Une case de la grille de Mots Croisés. `null` dans la grille signifie
/// une case noire (ne fait partie d'aucun mot). Sinon, la case porte la
/// lettre attendue, la saisie actuelle du joueur, et éventuellement le
/// numéro affiché si elle démarre un ou plusieurs mots.
class CrosswordCellState {
  final String expectedLetter;
  String currentInput;
  final int? number;
  bool isError;

  CrosswordCellState({
    required this.expectedLetter,
    this.currentInput = '',
    this.number,
    this.isError = false,
  });

  bool get isFilled => currentInput.isNotEmpty;
  bool get isCorrect => currentInput == expectedLetter;
}
