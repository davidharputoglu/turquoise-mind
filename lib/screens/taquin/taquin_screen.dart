import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/localization/localization_manager.dart';
import '../../config/rune_themes/rune_theme_manager.dart';
import '../../config/taquin/taquin_game_controller.dart';
import '../../widgets/game_common.dart';
import '../../widgets/rune_watermark_background.dart';
import '../common/timed_game_screen.dart';

/// Point d'entrée du Taquin : choix de la taille (3×3 ou 4×4), puis
/// plateau de jeu.
class TaquinScreen extends StatelessWidget {
  const TaquinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TimedGameScreen<TaquinController>(
      createController: (ctx) =>
          TaquinController(runeThemeManager: ctx.read<RuneThemeManager>()),
      pickerBuilder: (ctx, controller, hasSavedGame) =>
          _TaquinPicker(controller: controller, hasSavedGame: hasSavedGame),
      playBuilder: (ctx, controller) => _TaquinPlay(controller: controller),
      resultTitle: (ctx, controller) =>
          ctx.read<LocalizationManager>().t('taquin.completed_title'),
      resultDetails: (ctx, controller) {
        final t = ctx.read<LocalizationManager>().t;
        return [
          t('common.completed_time',
              args: {'time': formatGameDuration(controller.elapsedSeconds)}),
          t('taquin.completed_moves',
              args: {'count': controller.moveCount.toString()}),
        ];
      },
    );
  }
}

class _TaquinPicker extends StatefulWidget {
  final TaquinController controller;
  final bool hasSavedGame;
  const _TaquinPicker({required this.controller, required this.hasSavedGame});

  @override
  State<_TaquinPicker> createState() => _TaquinPickerState();
}

class _TaquinPickerState extends State<_TaquinPicker> {
  bool _runeMode = false;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t('main_menu.taquin'))),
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
                  Text(t('taquin.choose_size'), style: theme.textTheme.titleLarge),
                  const SizedBox(height: 20),
                  for (final size in const [3, 4]) ...[
                    ElevatedButton(
                      onPressed: () => widget.controller
                          .startNewGame(size, runeMode: _runeMode),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: Text(t('taquin.size_$size')),
                    ),
                    const SizedBox(height: 10),
                  ],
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

class _TaquinPlay extends StatelessWidget {
  final TaquinController controller;
  const _TaquinPlay({required this.controller});

  Future<void> _onRestart(BuildContext context) async {
    final confirmed = await confirmGameAbandon(context);
    if (confirmed) await controller.abandonGame();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('main_menu.taquin')),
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
                          t('taquin.moves',
                              args: {'count': controller.moveCount.toString()}),
                        ),
                        if (controller.runeModeEnabled)
                          Icon(Icons.auto_awesome,
                              size: 18, color: theme.colorScheme.primary),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (controller.isPaused)
                      GamePausedCard(controller: controller)
                    else
                      _TaquinBoard(controller: controller),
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

class _TaquinBoard extends StatelessWidget {
  final TaquinController controller;
  const _TaquinBoard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: controller.size,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        itemCount: controller.tileCount,
        itemBuilder: (context, index) {
          final value = controller.tiles[index];
          if (value == 0) return const SizedBox.shrink();
          return ElevatedButton(
            onPressed: () => controller.moveTile(index),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              textStyle: TextStyle(
                fontSize: controller.size == 3 ? 32 : 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: Text('$value'),
          );
        },
      ),
    );
  }
}
