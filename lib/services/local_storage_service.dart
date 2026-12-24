import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service générique d'accès au stockage local de l'application.
/// SharedPreferences pour les valeurs simples, fichiers JSON dans
/// documents/config/ pour les structures plus riches.
class LocalStorageService {
  static const String _customThemeFile = 'custom_theme.json';
  static const String _watermarkFile = 'watermark_phrases.json';
  static const String _translationFile = 'translation_settings.json';
  static const String _runeProgressFile = 'rune_theme_progress.json';
  static const String _runeHighscoresFile = 'rune_highscores.json';

  Future<String?> readString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> writeString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<File> _configFile(String name) async {
    final dir = await getApplicationDocumentsDirectory();
    final configDir = Directory('${dir.path}/config');
    if (!await configDir.exists()) {
      await configDir.create(recursive: true);
    }
    return File('${configDir.path}/$name');
  }

  Future<Map<String, dynamic>?> _readJsonMap(String fileName) async {
    try {
      final file = await _configFile(fileName);
      if (!await file.exists()) return null;
      return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<List<dynamic>?> _readJsonList(String fileName) async {
    try {
      final file = await _configFile(fileName);
      if (!await file.exists()) return null;
      return jsonDecode(await file.readAsString()) as List<dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeJson(String fileName, Object data) async {
    final file = await _configFile(fileName);
    await file.writeAsString(jsonEncode(data));
  }

  // --------------------------- Thème personnalisé ---------------------------

  Future<Map<String, dynamic>?> readCustomThemeJson() =>
      _readJsonMap(_customThemeFile);

  Future<void> writeCustomThemeJson(Map<String, dynamic> data) =>
      _writeJson(_customThemeFile, data);

  // ------------------------------ Filigrane ---------------------------------

  Future<List<dynamic>?> readWatermarkPhrasesJson() =>
      _readJsonList(_watermarkFile);

  Future<void> writeWatermarkPhrasesJson(List<Map<String, dynamic>> data) =>
      _writeJson(_watermarkFile, data);

  // ----------------------------- Traduction ----------------------------------

  Future<Map<String, dynamic>?> readTranslationSettingsJson() =>
      _readJsonMap(_translationFile);

  Future<void> writeTranslationSettingsJson(Map<String, dynamic> data) =>
      _writeJson(_translationFile, data);

  // -------------------- Progression des thèmes de runes -----------------------

  /// Compteurs de progression (parties jouées en style runique par jeu,
  /// meilleurs scores atteints...) utilisés pour déterminer quels thèmes
  /// de runes sont débloqués. Voir RuneThemeManager.
  Future<Map<String, dynamic>?> readRuneProgressJson() =>
      _readJsonMap(_runeProgressFile);

  Future<void> writeRuneProgressJson(Map<String, dynamic> data) =>
      _writeJson(_runeProgressFile, data);

  // ------------------- Highscore local dédié aux runes -------------------------

  Future<List<dynamic>?> readRuneHighscoresJson() =>
      _readJsonList(_runeHighscoresFile);

  Future<void> writeRuneHighscoresJson(List<Map<String, dynamic>> data) =>
      _writeJson(_runeHighscoresFile, data);

  // ------------------- Sauvegarde de partie en cours (générique) -------------------

  /// Sauvegarde/reprise d'une partie en cours, par jeu (ex. "sudoku",
  /// "crossword", "mahjong"). Un seul fichier par jeu : reprendre une
  /// nouvelle partie écrase l'ancienne sauvegarde de ce jeu.
  Future<Map<String, dynamic>?> readGameStateJson(String gameId) =>
      _readJsonMap('game_state_$gameId.json');

  Future<void> writeGameStateJson(String gameId, Map<String, dynamic> data) =>
      _writeJson('game_state_$gameId.json', data);

  Future<void> clearGameState(String gameId) async {
    try {
      final file = await _configFile('game_state_$gameId.json');
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Rien à faire si le fichier n'existe pas ou est déjà supprimé.
    }
  }
}
