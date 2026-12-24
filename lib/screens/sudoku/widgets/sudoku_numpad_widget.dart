import 'package:flutter/material.dart';

import '../../../config/sudoku/sudoku_game_controller.dart';

/// Pavé numérique dédié au Sudoku (1-9 + effacer + bascule "notes"),
/// dimensionné pour rester confortable au doigt sur Android (cases
/// d'au moins 48dp, recommandation Material Design), pas seulement à
/// la souris.
class SudokuNumpadWidget extends StatelessWidget {
  final SudokuGameController controller;

  const SudokuNumpadWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (var n = 1; n <= 9; n++)
              _NumberKey(
                number: n,
                onTap: () => controller.inputNumber(n),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ActionKey(
              icon: Icons.backspace_outlined,
              onTap: controller.eraseCell,
            ),
            const SizedBox(width: 10),
            _ActionKey(
              icon: Icons.undo,
              onTap: controller.canUndo ? controller.undo : null,
            ),
            const SizedBox(width: 10),
            _ActionKey(
              icon: Icons.edit_outlined,
              isToggled: controller.notesMode,
              onTap: controller.toggleNotesMode,
              activeColor: theme.colorScheme.primary,
            ),
          ],
        ),
      ],
    );
  }
}

class _NumberKey extends StatelessWidget {
  final int number;
  final VoidCallback onTap;

  const _NumberKey({required this.number, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Text(
            '$number',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _ActionKey extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isToggled;
  final Color? activeColor;

  const _ActionKey({
    required this.icon,
    required this.onTap,
    this.isToggled = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled = onTap == null;
    final borderColor = isToggled ? (activeColor ?? theme.colorScheme.primary) : theme.dividerColor;

    return Material(
      color: isToggled
          ? (activeColor ?? theme.colorScheme.primary).withValues(alpha: 0.12)
          : theme.cardColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          child: Icon(
            icon,
            size: 22,
            color: disabled
                ? theme.disabledColor
                : (isToggled ? (activeColor ?? theme.colorScheme.primary) : null),
          ),
        ),
      ),
    );
  }
}
