import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/localization/localization_manager.dart';
import '../../config/memory/memory_game_controller.dart';
import '../../config/rune_themes/rune_theme_manager.dart';
import '../../widgets/game_common.dart';
import '../../widgets/rune_watermark_background.dart';
import '../common/timed_game_screen.dart';

/// Symboles affichés sur les cartes du Memory (8 symboles au maximum).
const List<IconData> _memoryIcons = [
  Icons.star,
  Icons.favorite,
  Icons.bolt,
  Icons.diamond,
  Icons.music_note,
  Icons.pets,
  Icons.emoji_events,
  Icons.ac_unit,
];

/// Point d'entrée du Memory : choix du nombre de paires (6 ou 8), puis
/// plateau de jeu.
class MemoryScreen extends StatelessWidget {
  const MemoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TimedGameScreen<MemoryController>(
      createController: (ctx) =>
          MemoryController(runeThemeManager: ctx.read<RuneThemeManager>()),
      pickerBuilder: (ctx, controller, hasSavedGame) =>
          _MemoryPicker(controller: controller, hasSavedGame: hasSavedGame),
      playBuilder: (ctx, controller) => _MemoryPlay(controller: controller),
      resultTitle: (ctx, controller) =>
          ctx.read<LocalizationManager>().t('memory.completed_title'),
      resultDetails: (ctx, controller) {
        final t = ctx.read<LocalizationManager>().t;
        return [
          t('common.completed_time',
              args: {'time': formatGameDuration(controller.elapsedSeconds)}),
          t('memory.pairs_found', args: {
            'found': controller.foundPairs.toString(),
            'total': controller.totalPairs.toString(),
          }),
          t('memory.attempts', args: {'count': controller.attempts.toString()}),
        ];
      },
    );
  }
}

class _MemoryPicker extends StatefulWidget {
  final MemoryController controller;
  final bool hasSavedGame;
  const _MemoryPicker({required this.controller, required this.hasSavedGame});

  @override
  State<_MemoryPicker> createState() => _MemoryPickerState();
}

class _MemoryPickerState extends State<_MemoryPicker> {
  bool _runeMode = false;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t('main_menu.memory'))),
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
                  Text(t('memory.choose_size'), style: theme.textTheme.titleLarge),
                  const SizedBox(height: 20),
                  for (final pairs in const [6, 8]) ...[
                    ElevatedButton(
                      onPressed: () => widget.controller
                          .startNewGame(pairs, runeMode: _runeMode),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: Text(t('memory.size_$pairs')),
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

class _MemoryPlay extends StatelessWidget {
  final MemoryController controller;
  const _MemoryPlay({required this.controller});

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
        title: Text(t('main_menu.memory')),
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
                        Text(t('memory.pairs_found', args: {
                          'found': controller.foundPairs.toString(),
                          'total': controller.totalPairs.toString(),
                        })),
                        if (controller.runeModeEnabled)
                          Icon(Icons.auto_awesome,
                              size: 18, color: theme.colorScheme.primary),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (controller.isPaused)
                      GamePausedCard(controller: controller)
                    else
                      _MemoryBoard(controller: controller),
                    const SizedBox(height: 12),
                    Text(
                      t('memory.attempts',
                          args: {'count': controller.attempts.toString()}),
                      style: theme.textTheme.bodySmall,
                    ),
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

class _MemoryBoard extends StatelessWidget {
  final MemoryController controller;
  const _MemoryBoard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MemoryController.columns,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: controller.cards.length,
      itemBuilder: (context, index) {
        final faceUp = controller.isFaceUp(index);
        final isMatched = controller.matched.contains(index);
        final symbol = _memoryIcons[controller.cards[index] % _memoryIcons.length];
        return Card(
          margin: EdgeInsets.zero,
          color: faceUp
              ? theme.colorScheme.primary.withValues(alpha: isMatched ? 0.15 : 0.35)
              : theme.colorScheme.primary,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => controller.flipCard(index),
            child: Center(
              child: Icon(
                faceUp ? symbol : Icons.auto_awesome,
                size: 36,
                color: faceUp
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onPrimary,
              ),
            ),
          ),
        );
      },
    );
  }
}
