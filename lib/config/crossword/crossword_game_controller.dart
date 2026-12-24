import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/crossword/crossword_cell_state.dart';
import '../../models/crossword/crossword_level.dart';
import '../../models/game_type.dart';
import '../../services/local_storage_service.dart';
import '../rune_themes/rune_theme_manager.dart';

/// Gère l'intégralité d'une partie de Mots Croisés : grille dérivée du
/// niveau chargé, saisie (case par case, avec navigation clavier
/// physique ou virtuelle), minuteur, détection de victoire, score, et
/// sauvegarde locale de la partie en cours.
class CrosswordGameController extends ChangeNotifier {
  static const String _gameId = 'crossword';

  final LocalStorageService _storage = LocalStorageService();
  final RuneThemeManager? runeThemeManager;

  CrosswordGameController({this.runeThemeManager});

  CrosswordLevel? level;
  List<List<CrosswordCellState?>> grid = [];
  int? selectedRow;
  int? selectedCol;
  CrosswordDirection currentDirection = CrosswordDirection.across;
  int elapsedSeconds = 0;
  bool isCompleted = false;
  bool isPaused = false;
  bool runeModeEnabled = false;
  bool hasActiveGame = false;

  Timer? _ticker;

  // ------------------------------- Cycle de jeu -------------------------------

  Future<void> startNewGame(CrosswordLevel newLevel, {bool runeMode = false}) async {
    _ticker?.cancel();
    level = newLevel;
    grid = _buildGrid(newLevel);
    selectedRow = null;
    selectedCol = null;
    currentDirection = CrosswordDirection.across;
    elapsedSeconds = 0;
    isCompleted = false;
    isPaused = false;
    runeModeEnabled = runeMode;
    hasActiveGame = true;

    _selectFirstCell();
    _startTicker();
    await _persist();
    notifyListeners();
  }

  /// Vérifie si une partie sauvegardée existe, sans la charger ni
  /// l'appliquer — utilisé pour proposer un bouton "Reprendre" explicite
  /// plutôt que de reprendre automatiquement et silencieusement.
  Future<bool> hasSavedGame() async {
    return (await _storage.readGameStateJson(_gameId)) != null;
  }

  Future<bool> tryResume(List<CrosswordLevel> availableLevels) async {
    final saved = await _storage.readGameStateJson(_gameId);
    if (saved == null) return false;

    try {
      final levelId = saved['levelId'] as String;
      final matchedLevel = availableLevels.where((l) => l.id == levelId).firstOrNull;
      if (matchedLevel == null) return false;

      level = matchedLevel;
      grid = _buildGrid(matchedLevel);

      final savedCells = saved['cells'] as List;
      for (final entry in savedCells) {
        final map = entry as Map<String, dynamic>;
        final r = map['row'] as int;
        final c = map['col'] as int;
        final input = map['input'] as String;
        grid[r][c]?.currentInput = input;
      }

      elapsedSeconds = saved['elapsedSeconds'] as int? ?? 0;
      runeModeEnabled = saved['runeModeEnabled'] as bool? ?? false;
      selectedRow = null;
      selectedCol = null;
      isCompleted = false;
      isPaused = false;
      hasActiveGame = true;

      _refreshErrors();
      _selectFirstCell();
      _startTicker();
      notifyListeners();
      return true;
    } catch (_) {
      await _storage.clearGameState(_gameId);
      return false;
    }
  }

  Future<void> abandonGame() async {
    _ticker?.cancel();
    hasActiveGame = false;
    await _storage.clearGameState(_gameId);
    notifyListeners();
  }

  void resetToMenu() {
    hasActiveGame = false;
    notifyListeners();
  }

  // -------------------------------- Interaction --------------------------------

  void selectCell(int row, int col) {
    if (grid[row][col] == null) return;
    if (selectedRow == row && selectedCol == col) {
      // Un second tap sur la même case bascule l'orientation (utile
      // quand une case appartient à un mot horizontal ET vertical).
      currentDirection = currentDirection == CrosswordDirection.across
          ? CrosswordDirection.down
          : CrosswordDirection.across;
    } else {
      selectedRow = row;
      selectedCol = col;
    }
    notifyListeners();
  }

  void inputLetter(String letter) {
    final r = selectedRow;
    final c = selectedCol;
    if (r == null || c == null || isCompleted || isPaused) return;
    final cell = grid[r][c];
    if (cell == null) return;

    cell.currentInput = letter.toUpperCase();
    cell.isError = cell.isFilled && !cell.isCorrect;
    _moveToNextCell();
    _checkCompletion();
    notifyListeners();
    _persist();
  }

  void eraseCurrentCell() {
    final r = selectedRow;
    final c = selectedCol;
    if (r == null || c == null || isCompleted || isPaused) return;
    final cell = grid[r][c];
    if (cell == null) return;

    if (cell.isFilled) {
      cell.currentInput = '';
      cell.isError = false;
    } else {
      _moveToPreviousCell();
    }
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

  List<List<CrosswordCellState?>> _buildGrid(CrosswordLevel level) {
    final g = List.generate(
      level.rows,
      (_) => List<CrosswordCellState?>.filled(level.cols, null),
    );
    for (final entry in level.entries) {
      final coords = entry.cellCoordinates;
      for (var i = 0; i < coords.length; i++) {
        final (r, c) = coords[i];
        final letter = entry.answer[i];
        final isStart = i == 0;
        final existing = g[r][c];
        g[r][c] = CrosswordCellState(
          expectedLetter: letter,
          currentInput: existing?.currentInput ?? '',
          number: existing?.number ?? (isStart ? entry.number : null),
        );
      }
    }
    return g;
  }

  void _selectFirstCell() {
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        if (grid[r][c] != null) {
          selectedRow = r;
          selectedCol = c;
          return;
        }
      }
    }
  }

  void _moveToNextCell() {
    final r = selectedRow!;
    final c = selectedCol!;
    if (currentDirection == CrosswordDirection.across) {
      if (c + 1 < grid[r].length && grid[r][c + 1] != null) {
        selectedCol = c + 1;
      }
    } else {
      if (r + 1 < grid.length && grid[r + 1][c] != null) {
        selectedRow = r + 1;
      }
    }
  }

  void _moveToPreviousCell() {
    final r = selectedRow!;
    final c = selectedCol!;
    if (currentDirection == CrosswordDirection.across) {
      if (c - 1 >= 0 && grid[r][c - 1] != null) {
        selectedCol = c - 1;
      }
    } else {
      if (r - 1 >= 0 && grid[r - 1][c] != null) {
        selectedRow = r - 1;
      }
    }
  }

  /// Navigation clavier physique (desktop) : flèches directionnelles.
  void moveSelection(int deltaRow, int deltaCol) {
    final r = selectedRow;
    final c = selectedCol;
    if (r == null || c == null) return;
    final newR = r + deltaRow;
    final newC = c + deltaCol;
    if (newR < 0 || newR >= grid.length || newC < 0 || newC >= grid[0].length) return;
    if (grid[newR][newC] == null) return;
    selectedRow = newR;
    selectedCol = newC;
    if (deltaRow != 0) currentDirection = CrosswordDirection.down;
    if (deltaCol != 0) currentDirection = CrosswordDirection.across;
    notifyListeners();
  }

  void _refreshErrors() {
    for (final row in grid) {
      for (final cell in row) {
        if (cell == null) continue;
        cell.isError = cell.isFilled && !cell.isCorrect;
      }
    }
  }

  void _checkCompletion() {
    final complete = grid.every(
      (row) => row.every((cell) => cell == null || cell.isCorrect),
    );
    if (!complete) return;
    isCompleted = true;
    _ticker?.cancel();

    if (runeModeEnabled && runeThemeManager != null) {
      runeThemeManager!.recordGameCompleted(
        game: GameType.crossword,
        score: computeFinalScore(),
      );
    }
    _storage.clearGameState(_gameId);
  }

  /// Score basé sur le nombre de mots de la grille et la rapidité de
  /// résolution. Comme pour le Sudoku, ce barème est une première
  /// estimation à recalibrer une fois tous les jeux dotés d'un score.
  int computeFinalScore() {
    final wordCount = level?.entries.length ?? 1;
    final base = wordCount * 120;
    const parSecondsPerWord = 45;
    final parSeconds = wordCount * parSecondsPerWord;
    final timeRatio = ((parSeconds - elapsedSeconds) / parSeconds).clamp(0.0, 1.0);
    final timeBonus = (base * 0.5 * timeRatio).round();
    return (base + timeBonus).clamp(0, 1 << 30);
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
    if (!hasActiveGame || isCompleted || level == null) return;
    final cellsData = <Map<String, dynamic>>[];
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        final cell = grid[r][c];
        if (cell != null && cell.isFilled) {
          cellsData.add({'row': r, 'col': c, 'input': cell.currentInput});
        }
      }
    }
    await _storage.writeGameStateJson(_gameId, {
      'levelId': level!.id,
      'cells': cellsData,
      'elapsedSeconds': elapsedSeconds,
      'runeModeEnabled': runeModeEnabled,
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
