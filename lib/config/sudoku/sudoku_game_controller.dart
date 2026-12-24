import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/game_type.dart';
import '../../models/sudoku/sudoku_cell.dart';
import '../../models/sudoku/sudoku_difficulty.dart';
import '../../services/local_storage_service.dart';
import '../../services/sudoku/sudoku_generator.dart';
import '../rune_themes/rune_theme_manager.dart';

/// Un coup joué, conservé pour permettre l'annulation (Ctrl+Z).
class _SudokuMove {
  final int cellIndex;
  final int previousValue;
  final Set<int> previousNotes;
  final bool wasMistake;

  _SudokuMove({
    required this.cellIndex,
    required this.previousValue,
    required this.previousNotes,
    required this.wasMistake,
  });
}

/// Gère l'intégralité d'une partie de Sudoku : grille, sélection, saisie,
/// minuteur, annulation, détection de victoire, calcul du score, et
/// sauvegarde locale de la partie en cours pour pouvoir la reprendre.
class SudokuGameController extends ChangeNotifier {
  static const String _gameId = 'sudoku';

  final LocalStorageService _storage = LocalStorageService();
  final RuneThemeManager? runeThemeManager;

  SudokuGameController({this.runeThemeManager});

  List<SudokuCell> cells = [];
  List<int> solution = [];
  SudokuDifficulty difficulty = SudokuDifficulty.medium;
  int? selectedIndex;
  int elapsedSeconds = 0;
  int mistakeCount = 0;
  bool notesMode = false;
  bool isPaused = false;
  bool isCompleted = false;
  bool runeModeEnabled = false;
  bool hasActiveGame = false;

  final List<_SudokuMove> _undoStack = [];
  Timer? _ticker;

  bool get canUndo => _undoStack.isNotEmpty;

  // ------------------------------- Cycle de jeu -------------------------------

  /// Démarre une toute nouvelle partie, en écrasant une éventuelle partie
  /// en cours pour ce jeu.
  Future<void> startNewGame(
    SudokuDifficulty newDifficulty, {
    bool runeMode = false,
  }) async {
    _ticker?.cancel();
    final generated = SudokuGenerator.generate(newDifficulty);

    difficulty = newDifficulty;
    solution = generated.solution;
    cells = List.generate(81, (i) {
      final value = generated.puzzle[i];
      return SudokuCell(value: value, isGiven: value != 0);
    });
    selectedIndex = null;
    elapsedSeconds = 0;
    mistakeCount = 0;
    notesMode = false;
    isPaused = false;
    isCompleted = false;
    runeModeEnabled = runeMode;
    hasActiveGame = true;
    _undoStack.clear();

    _startTicker();
    await _persist();
    notifyListeners();
  }

  /// Vérifie si une partie sauvegardée existe, sans la charger ni
  /// l'appliquer — utilisé pour proposer un bouton "Reprendre" explicite
  /// plutôt que de reprendre automatiquement et silencieusement, ce qui
  /// empêcherait de voir les autres difficultés disponibles.
  Future<bool> hasSavedGame() async {
    return (await _storage.readGameStateJson(_gameId)) != null;
  }

  /// Tente de reprendre une partie sauvegardée. Retourne `true` si une
  /// partie a bien été restaurée, `false` sinon (aucune sauvegarde, ou
  /// sauvegarde corrompue/illisible).
  Future<bool> tryResume() async {
    final saved = await _storage.readGameStateJson(_gameId);
    if (saved == null) return false;

    try {
      difficulty = SudokuDifficulty.fromStorageKey(saved['difficulty'] as String?);
      solution = (saved['solution'] as List).cast<int>();
      final cellsJson = saved['cells'] as List;
      cells = cellsJson.map((c) {
        final map = c as Map<String, dynamic>;
        return SudokuCell(
          value: map['value'] as int,
          isGiven: map['isGiven'] as bool,
          notes: (map['notes'] as List).cast<int>().toSet(),
        );
      }).toList();
      elapsedSeconds = saved['elapsedSeconds'] as int? ?? 0;
      mistakeCount = saved['mistakeCount'] as int? ?? 0;
      runeModeEnabled = saved['runeModeEnabled'] as bool? ?? false;
      selectedIndex = null;
      isPaused = false;
      isCompleted = false;
      hasActiveGame = true;
      _undoStack.clear();

      _refreshErrors();
      _startTicker();
      notifyListeners();
      return true;
    } catch (_) {
      // Sauvegarde corrompue : on l'ignore plutôt que de planter.
      await _storage.clearGameState(_gameId);
      return false;
    }
  }

  /// Abandonne la partie en cours (sans la compter comme terminée) et
  /// efface sa sauvegarde.
  Future<void> abandonGame() async {
    _ticker?.cancel();
    hasActiveGame = false;
    await _storage.clearGameState(_gameId);
    notifyListeners();
  }

  /// À appeler après une partie terminée (victoire) pour revenir à
  /// l'écran de sélection de difficulté, sans repasser par
  /// [abandonGame] (la sauvegarde a déjà été effacée par
  /// [_checkCompletion]).
  void resetToMenu() {
    hasActiveGame = false;
    notifyListeners();
  }

  // -------------------------------- Interaction --------------------------------

  /// Sélectionne une case pour la mettre en évidence (y compris les
  /// cases "données" de l'énoncé, non modifiables — sélectionner un
  /// indice fixe doit quand même faire apparaître les autres cases
  /// partageant la même valeur, comme dans les autres jeux de Sudoku).
  /// La saisie reste bloquée séparément sur les cases données, voir
  /// [inputNumber] et [eraseCell].
  void selectCell(int index) {
    if (isCompleted) return;
    selectedIndex = index;
    notifyListeners();
  }

  void inputNumber(int value) {
    final index = selectedIndex;
    if (index == null || isCompleted || isPaused) return;
    final cell = cells[index];
    if (cell.isGiven) return;

    if (notesMode) {
      _pushUndo(index, wasMistake: false);
      if (cell.notes.contains(value)) {
        cell.notes.remove(value);
      } else {
        cell.notes.add(value);
      }
      notifyListeners();
      _persist();
      return;
    }

    final isMistake = value != solution[index];
    _pushUndo(index, wasMistake: isMistake);

    cell.value = value;
    cell.notes.clear();
    cell.isError = isMistake;
    if (isMistake) mistakeCount++;

    _checkCompletion();
    notifyListeners();
    _persist();
  }

  void eraseCell() {
    final index = selectedIndex;
    if (index == null || isCompleted || isPaused) return;
    final cell = cells[index];
    if (cell.isGiven || (cell.isEmpty && cell.notes.isEmpty)) return;

    _pushUndo(index, wasMistake: false);
    cell.value = 0;
    cell.notes.clear();
    cell.isError = false;
    notifyListeners();
    _persist();
  }

  void toggleNotesMode() {
    notesMode = !notesMode;
    notifyListeners();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    final move = _undoStack.removeLast();
    final cell = cells[move.cellIndex];
    cell.value = move.previousValue;
    cell.notes
      ..clear()
      ..addAll(move.previousNotes);
    if (move.wasMistake) mistakeCount = (mistakeCount - 1).clamp(0, 1 << 30);
    _refreshErrors();
    notifyListeners();
    _persist();
  }

  void togglePause() {
    isPaused = !isPaused;
    if (isPaused) {
      _ticker?.cancel();
    } else {
      _startTicker();
    }
    notifyListeners();
  }

  // ------------------------------- Fonctionnement interne -------------------------------

  void _pushUndo(int index, {required bool wasMistake}) {
    final cell = cells[index];
    _undoStack.add(
      _SudokuMove(
        cellIndex: index,
        previousValue: cell.value,
        previousNotes: Set<int>.from(cell.notes),
        wasMistake: wasMistake,
      ),
    );
    // Historique borné pour éviter une croissance illimitée sur une
    // très longue partie.
    if (_undoStack.length > 200) _undoStack.removeAt(0);
  }

  void _refreshErrors() {
    for (var i = 0; i < 81; i++) {
      final cell = cells[i];
      cell.isError = !cell.isEmpty && cell.value != solution[i];
    }
  }

  void _checkCompletion() {
    final complete = cells.every((c) => !c.isEmpty && !c.isError);
    if (!complete) return;
    isCompleted = true;
    _ticker?.cancel();

    if (runeModeEnabled && runeThemeManager != null) {
      runeThemeManager!.recordGameCompleted(
        game: GameType.sudoku,
        score: computeFinalScore(),
      );
    }
    _storage.clearGameState(_gameId);
  }

  /// Score final : score de base selon la difficulté, plus un bonus de
  /// rapidité (jusqu'à +50% du score de base si terminé bien avant le
  /// temps de référence), moins une pénalité par erreur commise.
  ///
  /// ⚠️ Ce barème est une première estimation, posée avant que les
  /// autres jeux (Mots Croisés, Mahjong...) n'aient leur propre système
  /// de score. Il mériterait d'être recalibré une fois tous les jeux en
  /// place, pour que les seuils de déblocage des thèmes de runes restent
  /// cohérents entre eux.
  int computeFinalScore() {
    final base = difficulty.baseScore;
    final parSeconds = _parSecondsFor(difficulty);
    final timeRatio = ((parSeconds - elapsedSeconds) / parSeconds).clamp(0.0, 1.0);
    final timeBonus = (base * 0.5 * timeRatio).round();
    final penalty = mistakeCount * 15;
    return (base + timeBonus - penalty).clamp(0, 1 << 30);
  }

  int _parSecondsFor(SudokuDifficulty d) {
    switch (d) {
      case SudokuDifficulty.easy:
        return 360;
      case SudokuDifficulty.medium:
        return 720;
      case SudokuDifficulty.hard:
        return 1200;
      case SudokuDifficulty.expert:
        return 1800;
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isPaused || isCompleted) return;
      elapsedSeconds++;
      notifyListeners();
      if (elapsedSeconds % 10 == 0) _persist();
    });
  }

  Future<void> _persist() async {
    if (!hasActiveGame || isCompleted) return;
    await _storage.writeGameStateJson(_gameId, {
      'difficulty': difficulty.storageKey,
      'solution': solution,
      'cells': cells
          .map((c) => {
                'value': c.value,
                'isGiven': c.isGiven,
                'notes': c.notes.toList(),
              })
          .toList(),
      'elapsedSeconds': elapsedSeconds,
      'mistakeCount': mistakeCount,
      'runeModeEnabled': runeModeEnabled,
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
