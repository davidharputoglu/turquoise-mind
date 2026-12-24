import 'dart:math';

/// Solveur de grilles de Sudoku 9x9, par backtracking avec heuristique
/// "MRV" (Minimum Remaining Values : on remplit toujours en priorité la
/// case vide qui a le moins de candidats possibles, ce qui réduit
/// énormément l'espace de recherche par rapport à un remplissage
/// case-par-case dans l'ordre).
///
/// La grille est représentée par une `List<int>` de 81 entiers (0 = case
/// vide, 1-9 = valeur), indexée par `row * 9 + col`.
class SudokuSolver {
  SudokuSolver._();

  static int _rowOf(int i) => i ~/ 9;
  static int _colOf(int i) => i % 9;
  static int _boxOf(int i) => (_rowOf(i) ~/ 3) * 3 + (_colOf(i) ~/ 3);

  /// Résout la grille [grid] en place (si possible) et retourne `true`
  /// en cas de succès. [random], si fourni, mélange l'ordre des
  /// candidats testés — utile pour générer des grilles variées.
  static bool solve(List<int> grid, {Random? random}) {
    return _solveRecursive(grid, random);
  }

  /// Compte le nombre de solutions distinctes de [grid], en s'arrêtant
  /// dès que [stopAt] solutions ont été trouvées (par défaut 2, car pour
  /// garantir l'unicité d'un puzzle on a seulement besoin de savoir s'il
  /// y en a "exactement une", "au moins deux", ou "aucune" — pas besoin
  /// de toutes les compter, ce qui serait très coûteux).
  static int countSolutions(List<int> grid, {int stopAt = 2}) {
    final workingGrid = List<int>.from(grid);
    var count = 0;
    void countRecursive() {
      if (count >= stopAt) return;
      final cellIndex = _findBestEmptyCell(workingGrid);
      if (cellIndex == -1) {
        count++;
        return;
      }
      for (final candidate in _candidatesFor(workingGrid, cellIndex)) {
        if (count >= stopAt) return;
        workingGrid[cellIndex] = candidate;
        countRecursive();
        workingGrid[cellIndex] = 0;
      }
    }

    countRecursive();
    return count;
  }

  static bool _solveRecursive(List<int> grid, Random? random) {
    final cellIndex = _findBestEmptyCell(grid);
    if (cellIndex == -1) return true; // Plus de case vide : résolu.

    var candidates = _candidatesFor(grid, cellIndex);
    if (random != null) candidates = candidates..shuffle(random);

    for (final candidate in candidates) {
      grid[cellIndex] = candidate;
      if (_solveRecursive(grid, random)) return true;
      grid[cellIndex] = 0;
    }
    return false;
  }

  /// Trouve la case vide ayant le moins de candidats possibles (heuristique
  /// MRV). Retourne -1 si la grille est complète.
  static int _findBestEmptyCell(List<int> grid) {
    var bestIndex = -1;
    var bestCount = 10;
    for (var i = 0; i < 81; i++) {
      if (grid[i] != 0) continue;
      final count = _candidatesFor(grid, i).length;
      if (count == 0) return i; // Impasse immédiate : autant le signaler vite.
      if (count < bestCount) {
        bestCount = count;
        bestIndex = i;
        if (bestCount == 1) break; // Cas trivial, inutile de chercher mieux.
      }
    }
    return bestIndex;
  }

  /// Liste des valeurs 1-9 encore valides pour la case [index], compte
  /// tenu de sa ligne, colonne et bloc 3x3.
  static List<int> _candidatesFor(List<int> grid, int index) {
    final row = _rowOf(index);
    final col = _colOf(index);
    final box = _boxOf(index);
    final used = <int>{};

    for (var i = 0; i < 81; i++) {
      if (grid[i] == 0) continue;
      if (_rowOf(i) == row || _colOf(i) == col || _boxOf(i) == box) {
        used.add(grid[i]);
      }
    }
    return [for (var v = 1; v <= 9; v++) if (!used.contains(v)) v];
  }

  /// Vérifie qu'une valeur peut être placée à [index] sans violer les
  /// règles du Sudoku — utilisé pour la validation en temps réel pendant
  /// que le joueur remplit la grille (pas seulement pendant la génération).
  static bool isValidPlacement(List<int> grid, int index, int value) {
    if (value == 0) return true;
    final row = _rowOf(index);
    final col = _colOf(index);
    final box = _boxOf(index);
    for (var i = 0; i < 81; i++) {
      if (i == index || grid[i] != value) continue;
      if (_rowOf(i) == row || _colOf(i) == col || _boxOf(i) == box) {
        return false;
      }
    }
    return true;
  }
}
