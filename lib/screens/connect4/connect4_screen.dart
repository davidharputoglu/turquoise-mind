import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/connect4/connect4_game_controller.dart';
import '../../config/localization/localization_manager.dart';
import '../../config/rune_themes/rune_theme_manager.dart';
import '../../widgets/game_common.dart';
import '../../widgets/rune_watermark_background.dart';
import '../common/timed_game_screen.dart';

const Color _playerOneColor = Color(0xFFE53935);
const Color _playerTwoColor = Color(0xFFFDD835);

/// Point d'entrée du « 4 en ligne » : choix du mode (ordinateur ou deux
/// joueurs), puis plateau de jeu.
class Connect4Screen extends StatelessWidget {
  const Connect4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return TimedGameScreen<Connect4Controller>(
      createController: (ctx) =>
          Connect4Controller(runeThemeManager: ctx.read<RuneThemeManager>()),
      pickerBuilder: (ctx, controller, hasSavedGame) =>
          _Connect4Picker(controller: controller, hasSavedGame: hasSavedGame),
      playBuilder: (ctx, controller) => _Connect4Play(controller: controller),
      resultTitle: (ctx, controller) {
        final t = ctx.read<LocalizationManager>().t;
        if (controller.isDraw) return t('connect4.draw_title');
        return t('connect4.win_title', args: {
          'player': _playerName(ctx, controller, controller.winner ?? 1),
        });
      },
      resultDetails: (ctx, controller) {
        final t = ctx.read<LocalizationManager>().t;
        return [
          t('common.completed_time',
              args: {'time': formatGameDuration(controller.elapsedSeconds)}),
          t('connect4.moves', args: {'count': controller.moveCount.toString()}),
        ];
      },
    );
  }
}

String _playerName(
  BuildContext context,
  Connect4Controller controller,
  int player,
) {
  final t = context.read<LocalizationManager>().t;
  if (player == 1) return t('connect4.player_one');
  return controller.vsAi ? t('connect4.ai_name') : t('connect4.player_two');
}

class _Connect4Picker extends StatefulWidget {
  final Connect4Controller controller;
  final bool hasSavedGame;
  const _Connect4Picker({required this.controller, required this.hasSavedGame});

  @override
  State<_Connect4Picker> createState() => _Connect4PickerState();
}

class _Connect4PickerState extends State<_Connect4Picker> {
  bool _runeMode = false;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t('main_menu.connect4'))),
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
                  Text(t('connect4.choose_mode'), style: theme.textTheme.titleLarge),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => widget.controller
                        .startNewGame(vsComputer: true, runeMode: _runeMode),
                    icon: const Icon(Icons.smart_toy_outlined),
                    label: Text(t('connect4.mode_vs_ai')),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => widget.controller
                        .startNewGame(vsComputer: false, runeMode: _runeMode),
                    icon: const Icon(Icons.people_outline),
                    label: Text(t('connect4.mode_two_players')),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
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

class _Connect4Play extends StatelessWidget {
  final Connect4Controller controller;
  const _Connect4Play({required this.controller});

  Future<void> _onRestart(BuildContext context) async {
    final confirmed = await confirmGameAbandon(context);
    if (confirmed) await controller.abandonGame();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);
    final currentName = _playerName(context, controller, controller.currentPlayer);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('main_menu.connect4')),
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
                        if (controller.runeModeEnabled)
                          Icon(Icons.auto_awesome,
                              size: 18, color: theme.colorScheme.primary),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (controller.isPaused)
                      GamePausedCard(controller: controller)
                    else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _PlayerDot(
                            color: controller.currentPlayer == 1
                                ? _playerOneColor
                                : _playerTwoColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t('connect4.turn', args: {'player': currentName}),
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Connect4Board(controller: controller),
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

class _PlayerDot extends StatelessWidget {
  final Color color;
  const _PlayerDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _Connect4Board extends StatelessWidget {
  final Connect4Controller controller;
  const _Connect4Board({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: AspectRatio(
        aspectRatio:
            Connect4Controller.columnCount / Connect4Controller.rowCount,
        child: Column(
          children: [
            for (var row = 0; row < Connect4Controller.rowCount; row++)
              Expanded(
                child: Row(
                  children: [
                    for (var col = 0; col < Connect4Controller.columnCount; col++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => controller.dropInColumn(col),
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _cellColor(
                                controller.cellAt(row, col),
                                theme,
                              ),
                              border: Border.all(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _cellColor(int value, ThemeData theme) {
    switch (value) {
      case 1:
        return _playerOneColor;
      case 2:
        return _playerTwoColor;
      default:
        return theme.cardColor;
    }
  }
}
