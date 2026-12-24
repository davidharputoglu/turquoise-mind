import 'package:flutter/material.dart';

import '../../../config/theme/app_themes.dart';
import '../../../config/sudoku/sudoku_game_controller.dart';
import '../../../models/sudoku/sudoku_cell.dart';

/// Affiche la grille 9x9 du Sudoku : cases données (figées), cases
/// remplies par le joueur, notes (crayon), mise en évidence de la case
/// sélectionnée, de sa ligne/colonne/bloc, et des cases partageant la
/// même valeur — pour une lecture confortable de la grille.
class SudokuGridWidget extends StatelessWidget {
  final SudokuGameController controller;

  const SudokuGridWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gameColors = theme.extension<GameColors>()!;
    final selected = controller.selectedIndex;
    final selectedValue =
        selected != null && controller.cells[selected].value != 0
            ? controller.cells[selected].value
            : null;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: gameColors.gridBorder, width: 2),
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 81,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 9,
          ),
          itemBuilder: (context, index) {
            final row = index ~/ 9;
            final col = index % 9;
            final cell = controller.cells[index];

            final isSelected = index == selected;
            final isPeer = selected != null &&
                !isSelected &&
                (row == selected ~/ 9 ||
                    col == selected % 9 ||
                    (row ~/ 3 == (selected ~/ 9) ~/ 3 && col ~/ 3 == (selected % 9) ~/ 3));
            final isSameValue = selectedValue != null &&
                !isSelected &&
                cell.value == selectedValue;

            Color backgroundColor;
            if (isSelected) {
              backgroundColor = gameColors.activeCell.withValues(alpha: 0.55);
            } else if (isSameValue) {
              backgroundColor = gameColors.activeCell.withValues(alpha: 0.28);
            } else if (isPeer) {
              backgroundColor = gameColors.activeCell.withValues(alpha: 0.10);
            } else {
              backgroundColor = theme.cardColor;
            }

            return GestureDetector(
              onTap: () => controller.selectCell(index),
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: gameColors.gridBorder,
                      width: row % 3 == 0 ? 1.6 : 0.4,
                    ),
                    left: BorderSide(
                      color: gameColors.gridBorder,
                      width: col % 3 == 0 ? 1.6 : 0.4,
                    ),
                    right: BorderSide(
                      color: gameColors.gridBorder,
                      width: col == 8 ? 1.6 : 0.4,
                    ),
                    bottom: BorderSide(
                      color: gameColors.gridBorder,
                      width: row == 8 ? 1.6 : 0.4,
                    ),
                  ),
                ),
                child: _CellContent(cell: cell, gameColors: gameColors, theme: theme),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CellContent extends StatelessWidget {
  final SudokuCell cell;
  final GameColors gameColors;
  final ThemeData theme;

  const _CellContent({required this.cell, required this.gameColors, required this.theme});

  @override
  Widget build(BuildContext context) {
    if (cell.value != 0) {
      Color textColor;
      if (cell.isError) {
        textColor = theme.colorScheme.error;
      } else if (cell.isGiven) {
        textColor = theme.colorScheme.onSurface;
      } else {
        textColor = theme.colorScheme.primary;
      }
      return Center(
        child: Text(
          '${cell.value}',
          style: TextStyle(
            fontSize: 20,
            fontWeight: cell.isGiven ? FontWeight.w600 : FontWeight.w500,
            color: textColor,
          ),
        ),
      );
    }

    final notes = cell.notes;
    if (notes.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(2),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
        itemCount: 9,
        itemBuilder: (context, i) {
          final n = i + 1;
          return Center(
            child: Text(
              notes.contains(n) ? '$n' : '',
              style: TextStyle(fontSize: 9, color: gameColors.textSecondary),
            ),
          );
        },
      ),
    );
  }
}
