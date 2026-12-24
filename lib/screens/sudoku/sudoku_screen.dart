import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/localization/localization_manager.dart';
import '../../config/rune_themes/rune_theme_manager.dart';
import '../../config/sudoku/sudoku_game_controller.dart';
import '../../models/sudoku/sudoku_difficulty.dart';
import '../../widgets/rune_watermark_background.dart';
import 'widgets/sudoku_grid_widget.dart';
import 'widgets/sudoku_numpad_widget.dart';

/// Point d'entrée du mode Sudoku : fournit le [SudokuGameController] et
/// bascule entre le sélecteur de difficulté et l'écran de jeu.
class SudokuScreen extends StatelessWidget {
  const SudokuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SudokuGameController>(
      create: (ctx) => SudokuGameController(
        runeThemeManager: ctx.read<RuneThemeManager>(),
      ),
      child: const _SudokuScreenBody(),
    );
  }
}

class _SudokuScreenBody extends StatefulWidget {
  const _SudokuScreenBody();

  @override
  State<_SudokuScreenBody> createState() => _SudokuScreenBodyState();
}

class _SudokuScreenBodyState extends State<_SudokuScreenBody> {
  bool _resumeChecked = false;
  bool _hasSavedGame = false;
  bool _completionDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = context.read<SudokuGameController>();
      final hasSaved = await controller.hasSavedGame();
      if (mounted) {
        setState(() {
          _hasSavedGame = hasSaved;
          _resumeChecked = true;
        });
      }
    });
  }

  Future<void> _showCompletionDialog(
    BuildContext context,
    SudokuGameController controller,
  ) async {
    final t = context.read<LocalizationManager>().t;
    final score = controller.computeFinalScore();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t('sudoku.completed_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t(
                  'sudoku.completed_time',
                  args: {'time': _formatDuration(controller.elapsedSeconds)},
                ),
              ),
              Text(
                t(
                  'sudoku.completed_mistakes',
                  args: {'count': controller.mistakeCount.toString()},
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t('sudoku.completed_score', args: {'score': score.toString()}),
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
    if (!_resumeChecked) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final controller = context.watch<SudokuGameController>();

    if (controller.isCompleted && !_completionDialogShown) {
      _completionDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showCompletionDialog(context, controller);
      });
    }

    if (!controller.hasActiveGame) {
      return _DifficultyPickerScreen(controller: controller, hasSavedGame: _hasSavedGame);
    }
    return _SudokuPlayScreen(controller: controller);
  }
}

String _formatDuration(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Écran de sélection de la difficulté avant de démarrer une partie.
class _DifficultyPickerScreen extends StatefulWidget {
  final SudokuGameController controller;
  final bool hasSavedGame;
  const _DifficultyPickerScreen({required this.controller, required this.hasSavedGame});

  @override
  State<_DifficultyPickerScreen> createState() => _DifficultyPickerScreenState();
}

class _DifficultyPickerScreenState extends State<_DifficultyPickerScreen> {
  bool _runeMode = false;
  bool _resuming = false;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t('main_menu.sudoku'))),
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
                              await widget.controller.tryResume();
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
                  Text(t('sudoku.choose_difficulty'), style: theme.textTheme.titleLarge),
                  const SizedBox(height: 20),
                  for (final difficulty in SudokuDifficulty.values) ...[
                    ElevatedButton(
                      onPressed: () async {
                        await widget.controller.startNewGame(
                          difficulty,
                          runeMode: _runeMode,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: Column(
                        children: [
                          Text(t(difficulty.translationKey)),
                          Text(
                            t(
                              'sudoku.clue_count',
                              args: {'count': difficulty.targetClueCount.toString()},
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onPrimary.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Écran de jeu : barre d'outils (minuteur, erreurs, pause), grille,
/// pavé numérique.
class _SudokuPlayScreen extends StatelessWidget {
  final SudokuGameController controller;
  const _SudokuPlayScreen({required this.controller});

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
    if (confirmed == true) {
      await controller.abandonGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t(controller.difficulty.translationKey)),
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
                            Text(_formatDuration(controller.elapsedSeconds)),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(Icons.error_outline,
                                size: 18, color: theme.colorScheme.error),
                            const SizedBox(width: 4),
                            Text(
                              t(
                                'sudoku.mistakes_counter',
                                args: {'count': controller.mistakeCount.toString()},
                              ),
                            ),
                          ],
                        ),
                        if (controller.runeModeEnabled)
                          Icon(Icons.auto_awesome,
                              size: 18, color: theme.colorScheme.primary),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (controller.isPaused)
                      _PausedOverlay(onResume: controller.togglePause, t: t)
                    else
                      SudokuGridWidget(controller: controller),
                    const SizedBox(height: 20),
                    if (!controller.isPaused) SudokuNumpadWidget(controller: controller),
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

class _PausedOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final String Function(String, {Map<String, String>? args}) t;
  const _PausedOverlay({required this.onResume, required this.t});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: theme.dividerColor, width: 2),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pause_circle_outline, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text(t('sudoku.paused'), style: theme.textTheme.titleMedium),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onResume,
                icon: const Icon(Icons.play_arrow),
                label: Text(t('sudoku.resume')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
