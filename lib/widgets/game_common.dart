import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/common/timed_game_controller.dart';
import '../config/localization/localization_manager.dart';

/// Formate une durée en minutes:secondes (ex. "2:07").
String formatGameDuration(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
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

/// Demande confirmation avant d'abandonner la partie en cours.
Future<bool> confirmGameAbandon(BuildContext context) async {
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
  return confirmed == true;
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
