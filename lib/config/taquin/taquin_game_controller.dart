import 'dart:math';

import '../../models/game_type.dart';
import '../common/timed_game_controller.dart';

/// Gère une partie de Taquin (puzzle coulissant) : grille 3×3 ou 4×4,
/// mélange toujours résoluble, coups, minuteur, score et sauvegarde.
class TaquinController extends TimedGameController {
  TaquinController({super.runeThemeManager}) : super(gameType: GameType.taquin);

  int size = 3;

  /// Cases de la grille, ligne par ligne. 0 représente la case vide.
  List<int> tiles = [];

  int moveCount = 0;

  int get tileCount => size * size;
  int get emptyIndex => tiles.indexOf(0);
  bool get isSolved => _checkSolved();

  Future<void> startNewGame(int newSize, {bool runeMode = false}) async {
    stopTicker();
    size = newSize;
    tiles = List<int>.generate(tileCount, (i) => (i + 1) % tileCount);
    final random = Random();
    do {
      tiles.shuffle(random);
    } while (isSolved || !_isSolvable);
    moveCount = 0;
    elapsedSeconds = 0;
    finalScore = 0;
    isPaused = false;
    isCompleted = false;
    runeModeEnabled = runeMode;
    hasActiveGame = true;
    startTicker();
    await persistState();
    notifyListeners();
  }

  /// Déplace la tuile d'index [index] si elle est voisine de la case vide.
  void moveTile(int index) {
    if (!hasActiveGame || isPaused || isCompleted) return;
    if (index < 0 || index >= tiles.length) return;
    if (!_isAdjacentToEmpty(index)) return;

    final empty = emptyIndex;
    tiles[empty] = tiles[index];
    tiles[index] = 0;
    moveCount++;

    if (isSolved) {
      finishGame(computeFinalScore());
      return;
    }
    notifyListeners();
    persistState();
  }

  /// Score final : base selon la taille, bonus de rapidité (jusqu'à
  /// +50%), moins une pénalité par coup joué.
  int computeFinalScore() {
    final base = size == 3 ? 300 : 600;
    final parSeconds = size == 3 ? 120 : 300;
    final timeRatio =
        ((parSeconds - elapsedSeconds) / parSeconds).clamp(0.0, 1.0);
    final timeBonus = (base * 0.5 * timeRatio).round();
    final penalty = moveCount * 2;
    return (base + timeBonus - penalty).clamp(0, 1 << 30).toInt();
  }

  bool _checkSolved() {
    if (tiles.length != tileCount) return false;
    for (var i = 0; i < tileCount - 1; i++) {
      if (tiles[i] != i + 1) return false;
    }
    return tiles[tileCount - 1] == 0;
  }

  bool _isAdjacentToEmpty(int index) {
    final empty = emptyIndex;
    if (empty < 0) return false;
    final r1 = index ~/ size;
    final c1 = index % size;
    final r2 = empty ~/ size;
    final c2 = empty % size;
    return (r1 - r2).abs() + (c1 - c2).abs() == 1;
  }

  /// Une grille de Taquin est résoluble si le nombre d'inversions est
  /// pair pour une largeur impaire. Pour une largeur paire, la parité
  /// dépend aussi de la ligne de la case vide comptée depuis le bas.
  bool get _isSolvable {
    final flat = tiles.where((t) => t != 0).toList();
    var inversions = 0;
    for (var i = 0; i < flat.length; i++) {
      for (var j = i + 1; j < flat.length; j++) {
        if (flat[i] > flat[j]) inversions++;
      }
    }
    if (size.isOdd) return inversions.isEven;
    final emptyRowFromBottom = size - (emptyIndex ~/ size);
    return (inversions + emptyRowFromBottom).isOdd;
  }

  @override
  Future<void> persistState() async {
    if (!hasActiveGame || isCompleted) return;
    await storage.writeGameStateJson(gameId, {
      'size': size,
      'tiles': tiles,
      'moveCount': moveCount,
      'elapsedSeconds': elapsedSeconds,
      'runeModeEnabled': runeModeEnabled,
    });
  }

  @override
  Future<void> restoreState(Map<String, dynamic> saved) async {
    final savedSize = saved['size'] as int;
    final savedTiles = (saved['tiles'] as List).cast<int>();
    if (savedSize < 2 || savedTiles.length != savedSize * savedSize) {
      throw const FormatException('Grille de Taquin invalide');
    }
    size = savedSize;
    tiles = savedTiles;
    moveCount = saved['moveCount'] as int? ?? 0;
    elapsedSeconds = saved['elapsedSeconds'] as int? ?? 0;
    runeModeEnabled = saved['runeModeEnabled'] as bool? ?? false;
    isPaused = false;
    isCompleted = false;
  }
}
