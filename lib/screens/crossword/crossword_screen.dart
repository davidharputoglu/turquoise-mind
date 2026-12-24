import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../config/crossword/crossword_game_controller.dart';
import '../../config/localization/localization_manager.dart';
import '../../config/rune_themes/rune_theme_manager.dart';
import '../../models/crossword/crossword_level.dart';
import '../../services/crossword/crossword_level_loader.dart';
import '../../widgets/rune_watermark_background.dart';
import 'widgets/crossword_clue_list_widget.dart';
import 'widgets/crossword_grid_widget.dart';
import 'widgets/crossword_keyboard_widget.dart';

/// Point d'entrée du mode Mots Croisés.
class CrosswordScreen extends StatelessWidget {
  const CrosswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CrosswordGameController>(
      create: (ctx) => CrosswordGameController(
        runeThemeManager: ctx.read<RuneThemeManager>(),
      ),
      child: const _CrosswordScreenBody(),
    );
  }
}

class _CrosswordScreenBody extends StatefulWidget {
  const _CrosswordScreenBody();

  @override
  State<_CrosswordScreenBody> createState() => _CrosswordScreenBodyState();
}

class _CrosswordScreenBodyState extends State<_CrosswordScreenBody> {
  bool _loading = true;
  bool _hasSavedGame = false;
  List<CrosswordLevel> _levels = [];
  bool _completionDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final locale = context.read<LocalizationManager>().currentLocale;
      final levels = await CrosswordLevelService.loadLevelsForLanguage(locale.code);
      final controller = context.read<CrosswordGameController>();
      final hasSaved = await controller.hasSavedGame();
      if (mounted) {
        setState(() {
          _levels = levels;
          _hasSavedGame = hasSaved;
          _loading = false;
        });
      }
    });
  }

  Future<void> _showCompletionDialog(
    BuildContext context,
    CrosswordGameController controller,
  ) async {
    final t = context.read<LocalizationManager>().t;
    final score = controller.computeFinalScore();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t('crossword.completed_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t('crossword.completed_time',
                  args: {'time': _formatDuration(controller.elapsedSeconds)})),
              const SizedBox(height: 8),
              Text(
                t('crossword.completed_score', args: {'score': score.toString()}),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: Text(t('sudoku.back_to_menu')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                setState(() => _completionDialogShown = false);
                controller.resetToMenu();
              },
              child: Text(t('sudoku.play_again')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final controller = context.watch<CrosswordGameController>();

    if (controller.isCompleted && !_completionDialogShown) {
      _completionDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showCompletionDialog(context, controller);
      });
    }

    if (!controller.hasActiveGame) {
      return _LevelPickerScreen(
        controller: controller,
        levels: _levels,
        hasSavedGame: _hasSavedGame,
      );
    }
    return _CrosswordPlayScreen(controller: controller);
  }
}

String _formatDuration(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Sélection du niveau à jouer, parmi ceux disponibles dans la langue
/// active du joueur (avec repli sur le français si aucun niveau
/// n'existe encore dans sa langue).
class _LevelPickerScreen extends StatefulWidget {
  final CrosswordGameController controller;
  final List<CrosswordLevel> levels;
  final bool hasSavedGame;
  const _LevelPickerScreen({
    required this.controller,
    required this.levels,
    required this.hasSavedGame,
  });

  @override
  State<_LevelPickerScreen> createState() => _LevelPickerScreenState();
}

class _LevelPickerScreenState extends State<_LevelPickerScreen> {
  bool _runeMode = false;
  bool _resuming = false;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t('main_menu.crossword'))),
      body: RuneWatermarkBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.hasSavedGame) ...[
                    ElevatedButton.icon(
                      onPressed: _resuming
                          ? null
                          : () async {
                              setState(() => _resuming = true);
                              await widget.controller.tryResume(widget.levels);
                            },
                      icon: _resuming
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.play_circle_outline),
                      label: Text(t('sudoku.resume_saved_game')),
                      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: Divider(color: theme.dividerColor)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(t('sudoku.or_new_game'), style: theme.textTheme.bodySmall),
                        ),
                        Expanded(child: Divider(color: theme.dividerColor)),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (widget.levels.isEmpty)
                    Text(t('crossword.no_levels'), style: theme.textTheme.bodyMedium)
                  else ...[
                    Text(t('crossword.choose_level'), style: theme.textTheme.titleLarge),
                    const SizedBox(height: 20),
                    for (final level in widget.levels) ...[
                      ElevatedButton(
                        onPressed: () async {
                          await widget.controller.startNewGame(level, runeMode: _runeMode);
                        },
                        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                        child: Text(
                          t('crossword.level_word_count',
                              args: {'count': level.entries.length.toString()}),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: Text(t('sudoku.rune_mode')),
                      subtitle: Text(t('sudoku.rune_mode_subtitle')),
                      value: _runeMode,
                      onChanged: (value) => setState(() => _runeMode = value),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Écran de jeu : grille, indices, clavier (virtuel sur mobile, physique
/// pris en charge directement sur desktop via le focus clavier).
class _CrosswordPlayScreen extends StatelessWidget {
  final CrosswordGameController controller;
  const _CrosswordPlayScreen({required this.controller});

  Future<void> _confirmAbandon(BuildContext context) async {
    final t = context.read<LocalizationManager>().t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('sudoku.abandon_title')),
        content: Text(t('sudoku.abandon_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(t('sudoku.abandon_confirm')),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.abandonGame();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      controller.eraseCurrentCell();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      controller.moveSelection(0, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      controller.moveSelection(0, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      controller.moveSelection(-1, 0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      controller.moveSelection(1, 0);
      return KeyEventResult.handled;
    }

    final label = key.keyLabel;
    if (label.length == 1 && RegExp(r'^[A-Za-z]$').hasMatch(label)) {
      controller.inputLetter(label.toUpperCase());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('main_menu.crossword')),
        actions: [
          IconButton(
            icon: Icon(controller.isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: controller.togglePause,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _confirmAbandon(context),
          ),
        ],
      ),
      body: Focus(
        autofocus: true,
        onKeyEvent: _handleKey,
        child: RuneWatermarkBackground(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.timer_outlined, size: 18),
                              const SizedBox(width: 4),
                              Text(_formatDuration(controller.elapsedSeconds)),
                            ],
                          ),
                          if (controller.runeModeEnabled)
                            Icon(Icons.auto_awesome, size: 18, color: theme.colorScheme.primary),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (controller.isPaused)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(Icons.pause_circle_outline,
                                  size: 56, color: theme.colorScheme.primary),
                              const SizedBox(height: 12),
                              Text(t('sudoku.paused'), style: theme.textTheme.titleMedium),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: controller.togglePause,
                                icon: const Icon(Icons.play_arrow),
                                label: Text(t('sudoku.resume')),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        CrosswordGridWidget(controller: controller),
                        const SizedBox(height: 16),
                        CrosswordClueListWidget(controller: controller),
                        const SizedBox(height: 16),
                        CrosswordKeyboardWidget(controller: controller),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
