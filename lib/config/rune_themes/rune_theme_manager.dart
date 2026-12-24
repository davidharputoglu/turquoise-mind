import 'package:flutter/foundation.dart';
import '../../models/game_type.dart';
import '../../models/rune_highscore_entry.dart';
import '../../models/rune_theme.dart';
import '../../services/local_storage_service.dart';

/// Gère la progression du joueur en style "runes turciques" à travers
/// les 3 jeux : nombre de parties jouées en runes, meilleur score
/// atteint, thèmes de runes débloqués, thème actif, et highscore local
/// dédié.
///
/// Les 3 moteurs de jeu (Sudoku, Mots Croisés, Mahjong — Étapes 5 à 7)
/// appelleront [recordGameCompleted] à chaque partie terminée en style
/// runique ; ce manager n'a besoin d'aucune modification à ce moment-là.
class RuneThemeManager extends ChangeNotifier {
  static const String _activeThemeKey = 'active_rune_theme';

  final LocalStorageService _storage = LocalStorageService();

  int _totalRuneGamesPlayed = 0;
  int _bestRuneScore = 0;
  String _activeThemeId = 'hun_great';
  List<RuneHighscoreEntry> _highscores = [];

  int get totalRuneGamesPlayed => _totalRuneGamesPlayed;
  int get bestRuneScore => _bestRuneScore;
  List<RuneHighscoreEntry> get highscores => List.unmodifiable(_highscores);

  RuneTheme get activeTheme => RuneTheme.all.firstWhere(
        (t) => t.id == _activeThemeId,
        orElse: () => RuneTheme.all.first,
      );

  bool isUnlocked(RuneTheme theme) {
    if (theme.isAlwaysUnlocked) return true;
    switch (theme.unlockType) {
      case RuneUnlockType.gamesPlayed:
        return _totalRuneGamesPlayed >= theme.threshold;
      case RuneUnlockType.scoreThreshold:
        return _bestRuneScore >= theme.threshold;
    }
  }

  /// Progression vers le déblocage (0.0 à 1.0), utile pour une barre de
  /// progression dans les Paramètres. 1.0 si déjà débloqué.
  double progressToward(RuneTheme theme) {
    if (isUnlocked(theme)) return 1.0;
    final current = theme.unlockType == RuneUnlockType.gamesPlayed
        ? _totalRuneGamesPlayed
        : _bestRuneScore;
    if (theme.threshold <= 0) return 1.0;
    return (current / theme.threshold).clamp(0.0, 1.0);
  }

  Future<void> init() async {
    final progress = await _storage.readRuneProgressJson();
    if (progress != null) {
      _totalRuneGamesPlayed = progress['totalRuneGamesPlayed'] as int? ?? 0;
      _bestRuneScore = progress['bestRuneScore'] as int? ?? 0;
      _activeThemeId = progress['activeThemeId'] as String? ?? 'hun_great';
    }

    final savedScores = await _storage.readRuneHighscoresJson();
    if (savedScores != null) {
      _highscores = savedScores
          .map((e) => RuneHighscoreEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  /// À appeler par les moteurs de jeu (Sudoku/Mots Croisés/Mahjong)
  /// chaque fois qu'une partie est terminée avec le style visuel
  /// "runes turciques" actif. Met à jour la progression, débloque les
  /// thèmes éligibles, et ajoute l'entrée au highscore local.
  Future<void> recordGameCompleted({
    required GameType game,
    required int score,
  }) async {
    _totalRuneGamesPlayed += 1;
    if (score > _bestRuneScore) _bestRuneScore = score;

    _highscores.add(
      RuneHighscoreEntry(game: game, score: score, date: DateTime.now()),
    );
    // Garde les 100 meilleures entrées seulement, pour ne pas faire
    // grossir indéfiniment le fichier local.
    _highscores.sort((a, b) => b.score.compareTo(a.score));
    if (_highscores.length > 100) {
      _highscores = _highscores.sublist(0, 100);
    }

    await _persistProgress();
    await _persistHighscores();
    notifyListeners();
  }

  Future<void> setActiveTheme(RuneTheme theme) async {
    if (!isUnlocked(theme)) return;
    _activeThemeId = theme.id;
    await _persistProgress();
    notifyListeners();
  }

  Future<void> _persistProgress() async {
    await _storage.writeRuneProgressJson({
      'totalRuneGamesPlayed': _totalRuneGamesPlayed,
      'bestRuneScore': _bestRuneScore,
      'activeThemeId': _activeThemeId,
    });
  }

  Future<void> _persistHighscores() async {
    await _storage.writeRuneHighscoresJson(
      _highscores.map((e) => e.toJson()).toList(),
    );
  }
}
