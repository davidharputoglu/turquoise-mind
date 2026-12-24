import '../../models/game_type.dart';
import '../../services/hangman/hangman_words.dart';
import '../common/timed_game_controller.dart';

/// Gère une partie de Pendu : mot choisi dans la banque de la langue
/// active, lettres proposées, 6 essais au maximum, score et sauvegarde.
class HangmanController extends TimedGameController {
  HangmanController({super.runeThemeManager, required this.languageCode})
      : super(gameType: GameType.hangman);

  static const int maxWrong = 6;

  final String languageCode;

  String word = '';
  Set<String> guessed = {};
  int wrongCount = 0;

  bool get isWon =>
      word.isNotEmpty && word.split('').every((letter) => guessed.contains(letter));
  bool get isLost => wrongCount >= maxWrong;
  int get remainingAttempts => (maxWrong - wrongCount).clamp(0, maxWrong);

  List<String> get wrongLetters =>
      guessed.where((letter) => !word.contains(letter)).toList()..sort();

  List<String> get alphabetLetters => HangmanWords.alphabetFor(languageCode).split('');

  /// Lettres du mot telles qu'affichées : la lettre si elle a été
  /// trouvée, une chaîne vide sinon (case à deviner).
  List<String> get displayLetters => word
      .split('')
      .map((letter) => guessed.contains(letter) ? letter : '')
      .toList();

  Future<void> startNewGame({bool runeMode = false}) async {
    stopTicker();
    word = HangmanWords.randomWord(languageCode);
    guessed = {};
    wrongCount = 0;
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

  /// Propose une lettre. Ignorée si la lettre a déjà été essayée, si la
  /// partie est en pause ou terminée.
  void guessLetter(String letter) {
    if (!hasActiveGame || isPaused || isCompleted || word.isEmpty) return;
    if (guessed.contains(letter)) return;

    guessed.add(letter);
    if (!word.contains(letter)) wrongCount++;

    if (isWon) {
      finishGame(computeFinalScore());
      return;
    }
    if (isLost) {
      finishGame(0);
      return;
    }
    notifyListeners();
    persistState();
  }

  /// Score final : 300 points de base, bonus de rapidité (jusqu'à
  /// +50%), moins une pénalité par lettre ratée.
  int computeFinalScore() {
    const base = 300;
    const parSeconds = 120;
    final timeRatio =
        ((parSeconds - elapsedSeconds) / parSeconds).clamp(0.0, 1.0);
    final timeBonus = (base * 0.5 * timeRatio).round();
    final penalty = wrongCount * 15;
    return (base + timeBonus - penalty).clamp(0, 1 << 30).toInt();
  }

  @override
  Future<void> persistState() async {
    if (!hasActiveGame || isCompleted) return;
    await storage.writeGameStateJson(gameId, {
      'word': word,
      'guessed': guessed.toList(),
      'wrongCount': wrongCount,
      'elapsedSeconds': elapsedSeconds,
      'runeModeEnabled': runeModeEnabled,
    });
  }

  @override
  Future<void> restoreState(Map<String, dynamic> saved) async {
    final savedWord = saved['word'] as String?;
    if (savedWord == null || savedWord.isEmpty) {
      throw const FormatException('Mot de Pendu invalide');
    }
    word = savedWord;
    guessed = (saved['guessed'] as List? ?? const []).cast<String>().toSet();
    wrongCount = saved['wrongCount'] as int? ?? 0;
    elapsedSeconds = saved['elapsedSeconds'] as int? ?? 0;
    runeModeEnabled = saved['runeModeEnabled'] as bool? ?? false;
    isPaused = false;
    isCompleted = false;
  }
}
