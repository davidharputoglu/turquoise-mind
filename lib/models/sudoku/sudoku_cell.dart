/// Une case de la grille de Sudoku (81 au total, indexées 0-80 ou via
/// [row]/[col] selon le contexte).
///
/// - [value] : 0 si vide, 1-9 sinon.
/// - [isGiven] : vrai si la case fait partie de l'énoncé de départ
///   (non modifiable par le joueur), faux si elle a été remplie par lui.
/// - [notes] : petites annotations ("crayon") — l'ensemble des chiffres
///   1-9 que le joueur a notés comme candidats possibles pour la case.
class SudokuCell {
  int value;
  final bool isGiven;
  final Set<int> notes;
  bool isError;

  SudokuCell({
    this.value = 0,
    this.isGiven = false,
    Set<int>? notes,
    this.isError = false,
  }) : notes = notes ?? <int>{};

  bool get isEmpty => value == 0;

  SudokuCell copy() {
    return SudokuCell(
      value: value,
      isGiven: isGiven,
      notes: Set<int>.from(notes),
      isError: isError,
    );
  }
}
