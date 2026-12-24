import '../models/game_type.dart';

/// Une entrée du tableau des meilleurs scores local dédié aux parties
/// jouées en style "runes turciques", tous jeux confondus. Chaque entrée
/// garde son jeu d'origine — les scores ne sont jamais comparés entre
/// jeux différents (Sudoku, Mots Croisés et Mahjong n'ont pas la même
/// échelle de score), seulement affichés ensemble et triés par date.
class RuneHighscoreEntry {
  final GameType game;
  final int score;
  final DateTime date;

  const RuneHighscoreEntry({
    required this.game,
    required this.score,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'game': game.name,
        'score': score,
        'date': date.toIso8601String(),
      };

  factory RuneHighscoreEntry.fromJson(Map<String, dynamic> json) {
    return RuneHighscoreEntry(
      game: GameType.values.firstWhere(
        (g) => g.name == json['game'],
        orElse: () => GameType.sudoku,
      ),
      score: json['score'] as int,
      date: DateTime.parse(json['date'] as String),
    );
  }
}
