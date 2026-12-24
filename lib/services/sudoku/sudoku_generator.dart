import 'dart:math';

import '../../models/sudoku/sudoku_difficulty.dart';
import 'sudoku_solver.dart';

/// Résultat de la génération : la grille complète (solution) et la
/// grille de départ (puzzle, avec des cases vides) correspondante.
class GeneratedSudoku {
  final List<int> solution; // 81 valeurs, grille complète
  final List<int> puzzle; // 81 valeurs, 0 = case à remplir par le joueur

  const GeneratedSudoku({required this.solution, required this.puzzle});
}

/// Génère des grilles de Sudoku 9x9 valides, avec une solution garantie
/// unique pour le puzzle produit.
class SudokuGenerator {
  SudokuGenerator._();

  /// Génère un puzzle complet pour la [difficulty] demandée.
  static GeneratedSudoku generate(SudokuDifficulty difficulty, {Random? seedRandom}) {
    final random = seedRandom ?? Random();

    // 1. Grille complète valide, remplie aléatoirement.
    final solution = List<int>.filled(81, 0);
    SudokuSolver.solve(solution, random: random);

    // 2. Retrait progressif de cases, en vérifiant l'unicité à chaque
    // étape, jusqu'à atteindre (au mieux) le nombre d'indices ciblé.
    final puzzle = List<int>.from(solution);
    final cellOrder = List<int>.generate(81, (i) => i)..shuffle(random);

    var cluesRemaining = 81;
    final targetClues = difficulty.targetClueCount;

    for (final index in cellOrder) {
      if (cluesRemaining <= targetClues) break;

      final backup = puzzle[index];
      puzzle[index] = 0;

      // Une grille symétrique (retrait en miroir) est esthétiquement
      // plus proche des grilles "professionnelles", mais complique la
      // garantie d'unicité à chaque étape. Pour cette v0.1, on privilégie
      // la fiabilité (unicité garantie à coup sûr) à l'esthétique de la
      // disposition des indices.
      final solutions = SudokuSolver.countSolutions(puzzle, stopAt: 2);
      if (solutions != 1) {
        // Le retrait casse l'unicité : on annule et on garde la case.
        puzzle[index] = backup;
      } else {
        cluesRemaining--;
      }
    }

    return GeneratedSudoku(solution: solution, puzzle: puzzle);
  }
}
