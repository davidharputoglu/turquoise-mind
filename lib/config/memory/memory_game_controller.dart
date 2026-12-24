import 'dart:math';

import '../../models/game_type.dart';
import '../common/timed_game_controller.dart';

/// Gère une partie de Memory : plateau de 6 ou 8 paires, retournement
/// de deux cartes, essais, minuteur, score et sauvegarde.
class MemoryController extends TimedGameController {
  MemoryController({super.runeThemeManager})
      : super(gameType: GameType.memory);

  static const int columns = 4;
  static const Duration mismatchDelay = Duration(milliseconds: 800);

  /// Nombre de paires (6 ou 8).
  int pairCount = 6;

  /// Identifiant de symbole pour chaque case, chaque paire en double.
  List<int> cards = [];

  /// Index des cartes déjà trouvées.
  Set<int> matched = {};

  /// Index des cartes actuellement visibles (1 ou 2).
  List<int> flipped = [];

  int attempts = 0;
  bool _busy = false;
  bool _disposed = false;

  int get totalPairs => pairCount;
  int get foundPairs => matched.length ~/ 2;
  int get rowCount => (cards.length / columns).ceil();

  bool isFaceUp(int index) => flipped.contains(index) || matched.contains(index);

  Future<void> startNewGame(int pairs, {bool runeMode = false}) async {
    stopTicker();
    pairCount = pairs;
    cards = [
      for (var i = 0; i < pairs; i++) ...[i, i],
    ]..shuffle(Random());
    matched = {};
    flipped = [];
    attempts = 0;
    _busy = false;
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

  /// Retourne la carte d'index [index]. Deux cartes différentes
  /// restent visibles un court instant, puis se retournent.
  void flipCard(int index) {
    if (!hasActiveGame || isPaused || isCompleted || _busy) return;
    if (index < 0 || index >= cards.length) return;
    if (isFaceUp(index)) return;

    flipped.add(index);
    if (flipped.length < 2) {
      notifyListeners();
      persistState();
      return;
    }

    attempts++;
    final first = flipped[0];
    final second = flipped[1];
    if (cards[first] == cards[second]) {
      matched.add(first);
      matched.add(second);
      flipped.clear();
      if (matched.length == cards.length) {
        finishGame(computeFinalScore());
        return;
      }
      notifyListeners();
      persistState();
      return;
    }

    _busy = true;
    notifyListeners();
    Future<void>.delayed(mismatchDelay, () {
      if (_disposed) return;
      flipped.clear();
      _busy = false;
      notifyListeners();
    });
  }

  /// Score final : 50 points de base par paire, bonus de rapidité
  /// (jusqu'à +50%), moins une pénalité par essai au-dessus du minimum.
  int computeFinalScore() {
    final base = pairCount * 50;
    final parSeconds = pairCount * 25;
    final timeRatio =
        ((parSeconds - elapsedSeconds) / parSeconds).clamp(0.0, 1.0);
    final timeBonus = (base * 0.5 * timeRatio).round();
    final extraAttempts = attempts - pairCount;
    final penalty = extraAttempts > 0 ? extraAttempts * 10 : 0;
    return (base + timeBonus - penalty).clamp(0, 1 << 30).toInt();
  }

  @override
  Future<void> persistState() async {
    if (!hasActiveGame || isCompleted) return;
    await storage.writeGameStateJson(gameId, {
      'pairCount': pairCount,
      'cards': cards,
      'matched': matched.toList(),
      'attempts': attempts,
      'elapsedSeconds': elapsedSeconds,
      'runeModeEnabled': runeModeEnabled,
    });
  }

  @override
  Future<void> restoreState(Map<String, dynamic> saved) async {
    final savedPairs = saved['pairCount'] as int;
    final savedCards = (saved['cards'] as List).cast<int>();
    final savedMatched = (saved['matched'] as List).cast<int>();
    if (savedPairs < 1 || savedCards.length != savedPairs * 2) {
      throw const FormatException('Plateau de Memory invalide');
    }
    pairCount = savedPairs;
    cards = savedCards;
    matched = savedMatched.toSet();
    flipped = [];
    attempts = saved['attempts'] as int? ?? 0;
    elapsedSeconds = saved['elapsedSeconds'] as int? ?? 0;
    runeModeEnabled = saved['runeModeEnabled'] as bool? ?? false;
    _busy = false;
    isPaused = false;
    isCompleted = false;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
