import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/game_type.dart';
import '../../services/local_storage_service.dart';
import '../rune_themes/rune_theme_manager.dart';

/// Base commune aux jeux simples (Taquin, Memory, 4 en ligne, Pendu) :
/// minuteur, pause, sauvegarde/reprise de la partie en cours, et
/// enregistrement du score dans le Highscore Runique quand la partie se
/// termine en style runique.
abstract class TimedGameController extends ChangeNotifier {
  TimedGameController({required this.gameType, this.runeThemeManager});

  final GameType gameType;
  final RuneThemeManager? runeThemeManager;
  @protected
  final LocalStorageService storage = LocalStorageService();

  int elapsedSeconds = 0;
  int finalScore = 0;
  bool isPaused = false;
  bool isCompleted = false;
  bool runeModeEnabled = false;
  bool hasActiveGame = false;

  Timer? _ticker;
  bool _isDisposed = false;

  String get gameId => gameType.name;

  /// Vrai après [dispose]. À vérifier avant de notifier après un délai
  /// (coup de l'ordinateur, retournement de cartes...).
  @protected
  bool get isDisposed => _isDisposed;

  /// Enregistre l'état courant de la partie (appelé par les sous-classes).
  @protected
  Future<void> persistState();

  /// Recharge une partie sauvegardée. Lève une exception si la
  /// sauvegarde est invalide ; [tryResume] l'efface alors.
  @protected
  Future<void> restoreState(Map<String, dynamic> saved);

  /// Vérifie si une partie sauvegardée existe, sans la charger.
  Future<bool> hasSavedGame() async =>
      (await storage.readGameStateJson(gameId)) != null;

  /// Tente de reprendre la partie sauvegardée. Retourne `true` si une
  /// partie a bien été restaurée, `false` sinon (aucune sauvegarde, ou
  /// sauvegarde illisible).
  Future<bool> tryResume() async {
    final saved = await storage.readGameStateJson(gameId);
    if (saved == null) return false;
    try {
      await restoreState(saved);
      hasActiveGame = true;
      startTicker();
      notifyListeners();
      return true;
    } catch (_) {
      await storage.clearGameState(gameId);
      return false;
    }
  }

  /// Abandonne la partie en cours et efface sa sauvegarde.
  Future<void> abandonGame() async {
    stopTicker();
    hasActiveGame = false;
    await storage.clearGameState(gameId);
    notifyListeners();
  }

  /// Retour à l'écran de choix après une partie terminée.
  void resetToMenu() {
    hasActiveGame = false;
    notifyListeners();
  }

  void togglePause() {
    isPaused = !isPaused;
    if (isPaused) {
      stopTicker();
    } else {
      startTicker();
    }
    notifyListeners();
  }

  /// Prépare une nouvelle partie : minuteur et score remis à zéro,
  /// sauvegarde initiale, puis notification de l'interface. À appeler à
  /// la fin de `startNewGame`, une fois les données du jeu en place.
  @protected
  Future<void> beginGame({required bool runeMode}) async {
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

  /// Restaure les champs communs d'une sauvegarde (minuteur et style
  /// runique). À appeler dans [restoreState] après les données du jeu.
  @protected
  void restoreCommon(Map<String, dynamic> saved) {
    elapsedSeconds = saved['elapsedSeconds'] as int? ?? 0;
    runeModeEnabled = saved['runeModeEnabled'] as bool? ?? false;
    isPaused = false;
    isCompleted = false;
  }

  @protected
  void startTicker() {
    stopTicker();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isPaused || isCompleted) return;
      elapsedSeconds++;
      notifyListeners();
      if (elapsedSeconds % 10 == 0) persistState();
    });
  }

  @protected
  void stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  /// Termine la partie : fige le score, arrête le minuteur, efface la
  /// sauvegarde et enregistre le score en style runique si activé.
  @protected
  Future<void> finishGame(int score) async {
    if (isCompleted) return;
    isCompleted = true;
    finalScore = score < 0 ? 0 : score;
    stopTicker();
    if (runeModeEnabled && runeThemeManager != null) {
      await runeThemeManager!.recordGameCompleted(
        game: gameType,
        score: finalScore,
      );
    }
    await storage.clearGameState(gameId);
    if (_isDisposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    stopTicker();
    super.dispose();
  }
}
