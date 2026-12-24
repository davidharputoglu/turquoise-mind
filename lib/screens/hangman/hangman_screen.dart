import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/hangman/hangman_game_controller.dart';
import '../../config/localization/localization_manager.dart';
import '../../config/rune_themes/rune_theme_manager.dart';
import '../../widgets/game_common.dart';
import '../../widgets/rune_watermark_background.dart';
import '../common/timed_game_screen.dart';

/// Point d'entrée du Pendu : bouton de démarrage, puis écran de jeu
/// (mot masqué, essais restants, clavier de lettres).
class HangmanScreen extends StatelessWidget {
  const HangmanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TimedGameScreen<HangmanController>(
      createController: (ctx) => HangmanController(
        runeThemeManager: ctx.read<RuneThemeManager>(),
        languageCode: ctx.read<LocalizationManager>().currentLocale.code,
      ),
      pickerBuilder: (ctx, controller, hasSavedGame) =>
          _HangmanPicker(controller: controller, hasSavedGame: hasSavedGame),
      playBuilder: (ctx, controller) => _HangmanPlay(controller: controller),
      resultTitle: (ctx, controller) {
        final t = ctx.read<LocalizationManager>().t;
        return t(controller.isWon ? 'hangman.win_title' : 'hangman.lose_title');
      },
      resultDetails: (ctx, controller) {
        final t = ctx.read<LocalizationManager>().t;
        return [
          t('hangman.word_was', args: {'word': controller.word}),
          t('common.completed_time',
              args: {'time': formatGameDuration(controller.elapsedSeconds)}),
        ];
      },
    );
  }
}

class _HangmanPicker extends StatefulWidget {
  final HangmanController controller;
  final bool hasSavedGame;
  const _HangmanPicker({required this.controller, required this.hasSavedGame});

  @override
  State<_HangmanPicker> createState() => _HangmanPickerState();
}

class _HangmanPickerState extends State<_HangmanPicker> {
  bool _runeMode = false;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t('main_menu.hangman'))),
      body: RuneWatermarkBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.hasSavedGame)
                    ResumeSavedGameSection(controller: widget.controller),
                  Icon(
                    Icons.text_fields,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        widget.controller.startNewGame(runeMode: _runeMode),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    child: Text(t('common.start')),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: Text(t('common.rune_mode')),
                    subtitle: Text(t('common.rune_mode_subtitle')),
                    value: _runeMode,
                    onChanged: (value) => setState(() => _runeMode = value),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HangmanPlay extends StatelessWidget {
  final HangmanController controller;
  const _HangmanPlay({required this.controller});

  Future<void> _onRestart(BuildContext context) async {
    final confirmed = await confirmGameAbandon(context);
    if (confirmed) await controller.abandonGame();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);
    final wrong = controller.wrongLetters;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('main_menu.hangman')),
        actions: [
          IconButton(
            icon: Icon(controller.isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: controller.togglePause,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _onRestart(context),
          ),
        ],
      ),
      body: RuneWatermarkBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, size: 18),
                            const SizedBox(width: 4),
                            Text(formatGameDuration(controller.elapsedSeconds)),
                          ],
                        ),
                        Text(
                          t('hangman.attempts_left',
                              args: {'count': controller.remainingAttempts.toString()}),
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                        if (controller.runeModeEnabled)
                          Icon(Icons.auto_awesome,
                              size: 18, color: theme.colorScheme.primary),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (controller.isPaused)
                      GamePausedCard(controller: controller)
                    else ...[
                      _HangmanWord(controller: controller),
                      const SizedBox(height: 16),
                      Text(
                        t('hangman.wrong_letters', args: {
                          'letters': wrong.isEmpty ? t('hangman.no_wrong') : wrong.join(' '),
                        }),
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      _HangmanKeyboard(controller: controller),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HangmanWord extends StatelessWidget {
  final HangmanController controller;
  const _HangmanWord({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final letters = controller.displayLetters;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final letter in letters)
          Container(
            width: 40,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: letter.isEmpty
                  ? null
                  : theme.colorScheme.primary.withValues(alpha: 0.15),
              border: Border.all(
                color: letter.isEmpty
                    ? theme.dividerColor
                    : theme.colorScheme.primary,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              letter,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}

class _HangmanKeyboard extends StatelessWidget {
  final HangmanController controller;
  const _HangmanKeyboard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (final letter in controller.alphabetLetters)
          _letterButton(theme, letter),
      ],
    );
  }

  Widget _letterButton(ThemeData theme, String letter) {
    final guessed = controller.guessed.contains(letter);
    final correct = guessed && controller.word.contains(letter);
    final wrong = guessed && !correct;
    final background = correct
        ? theme.colorScheme.primary
        : wrong
            ? theme.colorScheme.error.withValues(alpha: 0.3)
            : null;
    final foreground = correct
        ? theme.colorScheme.onPrimary
        : wrong
            ? theme.colorScheme.error
            : null;

    return OutlinedButton(
      onPressed: guessed ? null : () => controller.guessLetter(letter),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(42, 42),
        padding: EdgeInsets.zero,
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background,
        disabledForegroundColor: foreground,
      ),
      child: Text(letter),
    );
  }
}
