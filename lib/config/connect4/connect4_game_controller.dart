import '../../models/game_type.dart';
import '../common/timed_game_controller.dart';

/// Gère une partie de « 4 en ligne » (grille 7 colonnes × 6 lignes) :
/// deux joueurs locaux ou un joueur contre un ordinateur simple,
/// détection d'alignement de 4 jetons, score et sauvegarde.
class Connect4Controller extends TimedGameController {
  Connect4Controller({super.runeThemeManager})
      : super(gameType: GameType.connect4);

  static const int columnCount = 7;
  static const int rowCount = 6;
  static const Duration aiDelay = Duration(milliseconds: 450);

  /// Plateau ligne par ligne, ligne 0 en haut. 0 = vide, 1 = joueur 1
  /// (rouge), 2 = joueur 2 ou ordinateur (jaune).
  List<int> board = List<int>.filled(columnCount * rowCount, 0);

  int currentPlayer = 1;
  bool vsAi = true;
  int? winner;
  bool isDraw = false;
  int moveCount = 0;

  /// Incrémenté à chaque nouvelle partie ou reprise : un coup de
  /// l'ordinateur encore en attente pour l'ancienne partie est ignoré.
  int _sessionId = 0;

  int cellAt(int row, int col) => board[row * columnCount + col];
  bool isColumnFull(int col) => cellAt(0, col) != 0;

  Future<void> startNewGame({
    required bool vsComputer,
    bool runeMode = false,
  }) async {
    _sessionId++;
    board = List<int>.filled(columnCount * rowCount, 0);
    currentPlayer = 1;
    vsAi = vsComputer;
    winner = null;
    isDraw = false;
    moveCount = 0;
    await beginGame(runeMode: runeMode);
  }

  /// Fait tomber un jeton dans la colonne [col] pour le joueur courant.
  void dropInColumn(int col) {
    if (!hasActiveGame || isPaused || isCompleted) return;
    if (vsAi && currentPlayer != 1) return;
    if (col < 0 || col >= columnCount || isColumnFull(col)) return;

    _applyMove(col, currentPlayer);
    if (!isCompleted && _isAiTurn) _scheduleAiMove();
  }

  void _applyMove(int col, int player) {
    final row = _lowestEmptyRow(col);
    if (row < 0) return;
    board[row * columnCount + col] = player;
    moveCount++;

    if (_checkWin(row, col, player)) {
      winner = player;
      finishGame(computeFinalScore());
      return;
    }
    if (board.every((cell) => cell != 0)) {
      isDraw = true;
      finishGame(computeFinalScore());
      return;
    }
    currentPlayer = player == 1 ? 2 : 1;
    notifyListeners();
    persistState();
  }

  /// Score final : 500 points contre l'ordinateur, 400 à deux joueurs,
  /// 150 en cas de match nul, plus un bonus de rapidité (jusqu'à +50%).
  int computeFinalScore() {
    final base = winner != null ? (vsAi ? 500 : 400) : 150;
    const parSeconds = 240;
    final timeRatio =
        ((parSeconds - elapsedSeconds) / parSeconds).clamp(0.0, 1.0);
    final timeBonus = (base * 0.5 * timeRatio).round();
    return (base + timeBonus).clamp(0, 1 << 30).toInt();
  }

  int _lowestEmptyRow(int col) {
    for (var row = rowCount - 1; row >= 0; row--) {
      if (cellAt(row, col) == 0) return row;
    }
    return -1;
  }

  bool _checkWin(int row, int col, int player) {
    const directions = [
      [0, 1],
      [1, 0],
      [1, 1],
      [1, -1],
    ];
    for (final dir in directions) {
      var count = 1;
      for (final sign in [1, -1]) {
        var r = row + dir[0] * sign;
        var c = col + dir[1] * sign;
        while (r >= 0 &&
            r < rowCount &&
            c >= 0 &&
            c < columnCount &&
            cellAt(r, c) == player) {
          count++;
          r += dir[0] * sign;
          c += dir[1] * sign;
        }
      }
      if (count >= 4) return true;
    }
    return false;
  }

  /// Ordinateur simple : gagne s'il peut, bloque le joueur s'il peut,
  /// sinon joue au centre en priorité.
  int? _chooseAiColumn() {
    const centerFirst = [3, 2, 4, 1, 5, 0, 6];
    for (final player in [2, 1]) {
      for (final col in centerFirst) {
        if (!isColumnFull(col) && _moveWins(col, player)) return col;
      }
    }
    for (final col in centerFirst) {
      if (!isColumnFull(col)) return col;
    }
    return null;
  }

  bool _moveWins(int col, int player) {
    final row = _lowestEmptyRow(col);
    if (row < 0) return false;
    board[row * columnCount + col] = player;
    final wins = _checkWin(row, col, player);
    board[row * columnCount + col] = 0;
    return wins;
  }

  void _scheduleAiMove() {
    final session = _sessionId;
    Future<void>.delayed(aiDelay, () {
      if (isDisposed || session != _sessionId) return;
      if (!hasActiveGame || isPaused || isCompleted) return;
      if (!vsAi || currentPlayer != 2) return;
      final col = _chooseAiColumn();
      if (col != null) _applyMove(col, 2);
    });
  }

  @override
  Future<bool> tryResume() async {
    final resumed = await super.tryResume();
    if (resumed && _isAiTurn) _scheduleAiMove();
    return resumed;
  }

  @override
  void togglePause() {
    super.togglePause();
    if (!isPaused && !isCompleted && hasActiveGame && _isAiTurn) {
      _scheduleAiMove();
    }
  }

  bool get _isAiTurn => vsAi && currentPlayer == 2;

  @override
  Future<void> persistState() async {
    if (!hasActiveGame || isCompleted) return;
    await storage.writeGameStateJson(gameId, {
      'board': board,
      'currentPlayer': currentPlayer,
      'vsAi': vsAi,
      'moveCount': moveCount,
      'elapsedSeconds': elapsedSeconds,
      'runeModeEnabled': runeModeEnabled,
    });
  }

  @override
  Future<void> restoreState(Map<String, dynamic> saved) async {
    final savedBoard = (saved['board'] as List).cast<int>();
    if (savedBoard.length != columnCount * rowCount) {
      throw const FormatException('Plateau de 4 en ligne invalide');
    }
    board = savedBoard;
    currentPlayer = saved['currentPlayer'] as int? ?? 1;
    vsAi = saved['vsAi'] as bool? ?? true;
    moveCount = saved['moveCount'] as int? ?? 0;
    winner = null;
    isDraw = false;
    _sessionId++;
    restoreCommon(saved);
  }
}
