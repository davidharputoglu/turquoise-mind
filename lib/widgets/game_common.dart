import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/common/timed_game_controller.dart';
import '../config/localization/localization_manager.dart';
import 'rune_watermark_background.dart';

/// Formate une durée en minutes:secondes (ex. "2:07").
String formatGameDuration(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Page commune des sélecteurs de partie (Taquin, Memory, 4 en ligne,
/// Pendu) : titre, bouton « Reprendre la partie en cours » si une
/// sauvegarde existe, et contenu centré.
class GamePickerPage extends StatelessWidget {
  final String titleKey;
  final TimedGameController controller;
  final bool hasSavedGame;
  final List<Widget> children;

  const GamePickerPage({
    super.key,
    required this.titleKey,
    required this.controller,
    required this.hasSavedGame,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    return Scaffold(
      appBar: AppBar(title: Text(t(titleKey))),
      body: RuneWatermarkBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasSavedGame) ResumeSavedGameSection(controller: controller),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Page commune des plateaux de jeu : barre du haut (pause, abandon),
/// ligne d'état (minuteur, information du jeu), puis [children] ou la
/// carte « En pause ».
class GamePlayPage extends StatelessWidget {
  final String titleKey;
  final TimedGameController controller;

  /// Information affichée à droite du minuteur (coups, paires, essais...).
  final Widget? info;
  final List<Widget> children;

  const GamePlayPage({
    super.key,
    required this.titleKey,
    required this.controller,
    this.info,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t(titleKey)),
        actions: [
          IconButton(
            icon: Icon(controller.isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: controller.togglePause,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => confirmAndAbandonGame(context, controller),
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
                    GameStatusRow(controller: controller, info: info),
                    const SizedBox(height: 16),
                    if (controller.isPaused)
                      GamePausedCard(controller: controller)
                    else
                      ...children,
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

/// Ligne d'état d'une partie : minuteur à gauche, [info] et éventuelle
/// icône « style runique » à droite.
class GameStatusRow extends StatelessWidget {
  final TimedGameController controller;
  final Widget? info;

  const GameStatusRow({super.key, required this.controller, this.info});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final runeOn = controller.runeModeEnabled;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.timer_outlined, size: 18),
            const SizedBox(width: 4),
            Text(formatGameDuration(controller.elapsedSeconds)),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (info != null) info!,
            if (info != null && runeOn) const SizedBox(width: 8),
            if (runeOn)
              Icon(Icons.auto_awesome, size: 18, color: theme.colorScheme.primary),
          ],
        ),
      ],
    );
  }
}

/// Interrupteur « Style runique » des sélecteurs de partie.
class RuneModeSwitchTile extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const RuneModeSwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    return SwitchListTile(
      title: Text(t('common.rune_mode')),
      subtitle: Text(t('common.rune_mode_subtitle')),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Bouton « Reprendre la partie en cours » + séparateur, affiché en haut
/// du sélecteur de partie quand une sauvegarde existe.
class ResumeSavedGameSection extends StatefulWidget {
  final TimedGameController controller;
  const ResumeSavedGameSection({super.key, required this.controller});

  @override
  State<ResumeSavedGameSection> createState() => _ResumeSavedGameSectionState();
}

class _ResumeSavedGameSectionState extends State<ResumeSavedGameSection> {
  bool _resuming = false;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _resuming
              ? null
              : () async {
                  setState(() => _resuming = true);
                  final resumed = await widget.controller.tryResume();
                  if (!mounted) return;
                  if (!resumed) setState(() => _resuming = false);
                },
          icon: _resuming
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.play_circle_outline),
          label: Text(t('common.resume_saved_game')),
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Divider(color: theme.dividerColor)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(t('common.or_new_game'), style: theme.textTheme.bodySmall),
            ),
            Expanded(child: Divider(color: theme.dividerColor)),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Carte affichée à la place du plateau quand la partie est en pause.
class GamePausedCard extends StatelessWidget {
  final TimedGameController controller;
  const GamePausedCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pause_circle_outline, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(t('common.paused'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: controller.togglePause,
              icon: const Icon(Icons.play_arrow),
              label: Text(t('common.resume')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Demande confirmation, puis abandonne la partie en cours.
Future<void> confirmAndAbandonGame(
  BuildContext context,
  TimedGameController controller,
) async {
  final t = context.read<LocalizationManager>().t;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(t('common.abandon_title')),
      content: Text(t('common.abandon_message')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(t('common.cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(t('common.abandon_confirm')),
        ),
      ],
    ),
  );
  if (confirmed == true) await controller.abandonGame();
}

/// Affiche le dialogue de fin de partie avec les détails et le score.
/// « Retour à l'accueil » ferme aussi l'écran du jeu ; « Rejouer »
/// appelle [onPlayAgain].
Future<void> showGameCompletedDialog(
  BuildContext context, {
  required String title,
  required List<String> details,
  required int score,
  required VoidCallback onPlayAgain,
}) async {
  final t = context.read<LocalizationManager>().t;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...details.map(Text.new),
            const SizedBox(height: 8),
            Text(
              t('common.completed_score', args: {'score': score.toString()}),
              style: Theme.of(dialogContext).textTheme.titleMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: Text(t('common.back_to_menu')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onPlayAgain();
            },
            child: Text(t('common.play_again')),
          ),
        ],
      );
    },
  );
}
