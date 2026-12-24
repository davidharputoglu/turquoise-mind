import 'package:flutter/material.dart';

import '../../../config/crossword/crossword_game_controller.dart';
import '../../../config/theme/app_themes.dart';
import '../../../models/crossword/crossword_level.dart';

/// Affiche la grille de Mots Croisés : cases noires (bloquées), cases
/// blanches avec leur numéro éventuel et la lettre saisie, mise en
/// évidence du mot actuellement actif (ligne ou colonne selon
/// l'orientation sélectionnée) et de la case sélectionnée.
class CrosswordGridWidget extends StatelessWidget {
  final CrosswordGameController controller;

  const CrosswordGridWidget({super.key, required this.controller});

  bool _isPartOfActiveWord(int row, int col) {
    final selR = controller.selectedRow;
    final selC = controller.selectedCol;
    if (selR == null || selC == null) return false;
    if (controller.currentDirection == CrosswordDirection.across) {
      return row == selR;
    }
    return col == selC;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gameColors = theme.extension<GameColors>()!;
    final rows = controller.grid.length;
    final cols = rows > 0 ? controller.grid[0].length : 0;
    if (rows == 0 || cols == 0) return const SizedBox.shrink();

    return AspectRatio(
      aspectRatio: cols / rows,
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: gameColors.gridBorder, width: 2)),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rows * cols,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols),
          itemBuilder: (context, index) {
            final r = index ~/ cols;
            final c = index % cols;
            final cell = controller.grid[r][c];

            if (cell == null) {
              return Container(color: gameColors.gridBorder);
            }

            final isSelected = r == controller.selectedRow && c == controller.selectedCol;
            final isActiveWord = !isSelected && _isPartOfActiveWord(r, c);

            Color backgroundColor;
            if (isSelected) {
              backgroundColor = gameColors.activeCell.withValues(alpha: 0.55);
            } else if (isActiveWord) {
              backgroundColor = gameColors.activeCell.withValues(alpha: 0.18);
            } else {
              backgroundColor = theme.cardColor;
            }

            final textColor = cell.isError
                ? theme.colorScheme.error
                : theme.colorScheme.onSurface;

            return GestureDetector(
              onTap: () => controller.selectCell(r, c),
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  border: Border.all(color: gameColors.gridBorder, width: 0.4),
                ),
                child: Stack(
                  children: [
                    if (cell.number != null)
                      Positioned(
                        top: 1,
                        left: 2,
                        child: Text(
                          '${cell.number}',
                          style: TextStyle(fontSize: 8, color: gameColors.textSecondary),
                        ),
                      ),
                    Center(
                      child: Text(
                        cell.currentInput,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
