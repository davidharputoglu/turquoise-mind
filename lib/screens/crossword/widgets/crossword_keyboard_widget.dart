import 'package:flutter/material.dart';

import '../../../config/crossword/crossword_game_controller.dart';

/// Clavier virtuel A-Z affiché sur Android (sur desktop, le clavier
/// physique fonctionne directement — voir CrosswordScreen). Ne couvre
/// pour l'instant que les 26 lettres latines de base, suffisant pour les
/// niveaux français actuels (sans accents, comme il est d'usage dans les
/// grilles de mots croisés).
class CrosswordKeyboardWidget extends StatelessWidget {
  final CrosswordGameController controller;

  const CrosswordKeyboardWidget({super.key, required this.controller});

  static const List<String> _row1 = ['A', 'Z', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'];
  static const List<String> _row2 = ['Q', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'M'];
  static const List<String> _row3 = ['W', 'X', 'C', 'V', 'B', 'N'];

  Widget _buildKey(BuildContext context, String letter) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => controller.inputLetter(letter),
          child: Container(
            width: 30,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Text(letter, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final l in _row1) _buildKey(context, l),
        ]),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final l in _row2) _buildKey(context, l),
        ]),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final l in _row3) _buildKey(context, l),
            Padding(
              padding: const EdgeInsets.all(2),
              child: Material(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: controller.eraseCurrentCell,
                  child: Container(
                    width: 46,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: const Icon(Icons.backspace_outlined, size: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
