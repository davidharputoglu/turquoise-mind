import 'dart:convert';
import 'package:flutter/services.dart';

import '../../models/crossword/crossword_level.dart';

/// Charge les niveaux de Mots Croisés depuis `assets/crossword_levels/`.
///
/// Chaque niveau est un fichier JSON indépendant. La liste des fichiers
/// disponibles est déclarée ici plutôt que découverte dynamiquement (les
/// applications Flutter ne peuvent pas lister le contenu d'un dossier
/// d'assets à l'exécution) — ajouter un niveau demande donc de déposer
/// le fichier JSON *et* d'ajouter son nom à [_levelFiles].
class CrosswordLevelService {
  CrosswordLevelService._();

  static const List<String> _levelFiles = [
    'fr_turkic_01.json',
    'fr_turkic_02.json',
    'fr_turkic_03.json',
  ];

  static Future<List<CrosswordLevel>> loadAllLevels() async {
    final levels = <CrosswordLevel>[];
    for (final fileName in _levelFiles) {
      try {
        final raw = await rootBundle.loadString('assets/crossword_levels/$fileName');
        levels.add(CrosswordLevel.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {
        // Un niveau manquant ou mal formé ne doit pas empêcher les
        // autres de se charger.
      }
    }
    return levels;
  }

  static Future<List<CrosswordLevel>> loadLevelsForLanguage(String languageCode) async {
    final all = await loadAllLevels();
    final filtered = all.where((l) => l.languageCode == languageCode).toList();
    // Repli sur le français si aucun niveau n'existe encore dans la
    // langue active du joueur (bibliothèque de contenu en construction).
    if (filtered.isEmpty) {
      return all.where((l) => l.languageCode == 'fr').toList();
    }
    return filtered;
  }
}
