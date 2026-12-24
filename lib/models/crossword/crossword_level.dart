/// Orientation d'un mot dans la grille.
enum CrosswordDirection { across, down }

/// Un mot placé dans la grille : sa position de départ, sa longueur (via
/// [answer].length), son orientation, l'indice à afficher au joueur, et
/// son numéro d'ordre affiché dans la grille (1, 2, 3...).
class CrosswordEntry {
  final int number;
  final String answer; // en MAJUSCULES, sans accents ni espaces
  final String clue;
  final int startRow;
  final int startCol;
  final CrosswordDirection direction;

  const CrosswordEntry({
    required this.number,
    required this.answer,
    required this.clue,
    required this.startRow,
    required this.startCol,
    required this.direction,
  });

  /// Les coordonnées (row, col) de chaque lettre du mot dans la grille.
  List<(int, int)> get cellCoordinates {
    return List.generate(answer.length, (i) {
      return direction == CrosswordDirection.across
          ? (startRow, startCol + i)
          : (startRow + i, startCol);
    });
  }

  factory CrosswordEntry.fromJson(Map<String, dynamic> json) {
    return CrosswordEntry(
      number: json['number'] as int,
      answer: (json['answer'] as String).toUpperCase(),
      clue: json['clue'] as String,
      startRow: json['startRow'] as int,
      startCol: json['startCol'] as int,
      direction: json['direction'] == 'down'
          ? CrosswordDirection.down
          : CrosswordDirection.across,
    );
  }
}

/// Un niveau complet de Mots Croisés : dimensions de la grille et liste
/// des mots qui la composent. Les cases non couvertes par un mot sont
/// des cases noires (bloquées).
class CrosswordLevel {
  final String id;
  final String languageCode; // fr, en, tr, es, pt, ar, it
  final int rows;
  final int cols;
  final List<CrosswordEntry> entries;

  const CrosswordLevel({
    required this.id,
    required this.languageCode,
    required this.rows,
    required this.cols,
    required this.entries,
  });

  factory CrosswordLevel.fromJson(Map<String, dynamic> json) {
    return CrosswordLevel(
      id: json['id'] as String,
      languageCode: json['languageCode'] as String,
      rows: json['rows'] as int,
      cols: json['cols'] as int,
      entries: (json['entries'] as List)
          .map((e) => CrosswordEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
