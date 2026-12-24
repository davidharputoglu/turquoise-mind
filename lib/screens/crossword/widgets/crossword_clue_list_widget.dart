import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/crossword/crossword_game_controller.dart';
import '../../../config/localization/localization_manager.dart';
import '../../../models/crossword/crossword_level.dart';

/// Liste des indices, séparés en "Horizontal" et "Vertical", avec
/// l'indice correspondant au mot actuellement sélectionné mis en valeur.
/// Toucher un indice sélectionne directement la première case du mot
/// correspondant.
class CrosswordClueListWidget extends StatelessWidget {
  final CrosswordGameController controller;

  const CrosswordClueListWidget({super.key, required this.controller});

  bool _isActiveEntry(CrosswordEntry entry) {
    final r = controller.selectedRow;
    final c = controller.selectedCol;
    if (r == null || c == null) return false;
    if (entry.direction != controller.currentDirection) return false;
    return entry.cellCoordinates.any((coord) => coord.$1 == r && coord.$2 == c);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);
    final level = controller.level;
    if (level == null) return const SizedBox.shrink();

    final across = level.entries.where((e) => e.direction == CrosswordDirection.across).toList();
    final down = level.entries.where((e) => e.direction == CrosswordDirection.down).toList();

    Widget buildSection(String title, List<CrosswordEntry> entries) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          ...entries.map((entry) {
            final isActive = _isActiveEntry(entry);
            return InkWell(
              onTap: () {
                controller.currentDirection = entry.direction;
                controller.selectCell(entry.startRow, entry.startCol);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  '${entry.number}. ${entry.clue}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isActive ? theme.colorScheme.primary : null,
                    fontWeight: isActive ? FontWeight.bold : null,
                  ),
                ),
              ),
            );
          }),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: buildSection(t('crossword.across_label'), across)),
        const SizedBox(width: 16),
        Expanded(child: buildSection(t('crossword.down_label'), down)),
      ],
    );
  }
}
