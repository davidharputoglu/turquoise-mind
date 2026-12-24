import 'package:flutter/material.dart';

/// Séparateur visuel composé de vraies runes turciques anciennes,
/// purement ornemental. Utilisable dans Crédits, écrans légaux, etc.
class RuneDivider extends StatelessWidget {
  final double fontSize;
  final Color? color;
  const RuneDivider({super.key, this.fontSize = 22, this.color});

  static const String _ornament = '\u{10C16}\u{10C34}\u{10C2D}\u{10C34}\u{10C16}';

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ?? Theme.of(context).colorScheme.primary.withValues(alpha: 0.6);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        _ornament,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'NotoSansOldTurkic',
          fontSize: fontSize,
          color: effectiveColor,
          letterSpacing: 4,
        ),
      ),
    );
  }
}
