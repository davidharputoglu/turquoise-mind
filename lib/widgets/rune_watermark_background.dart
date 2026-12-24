import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/watermark/watermark_manager.dart';

/// Enveloppe un écran pour afficher, derrière son contenu, un filigrane
/// discret composé des phrases du joueur translittérées en runes.
/// N'affiche rien si désactivé ou si aucune phrase n'est définie.
class RuneWatermarkBackground extends StatelessWidget {
  final Widget child;
  const RuneWatermarkBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final watermarkManager = context.watch<WatermarkManager>();
    if (!watermarkManager.enabled || watermarkManager.phrases.isEmpty) {
      return child;
    }

    final combinedText = watermarkManager.phrases
        .map((p) => p.runicText)
        .where((t) => t.isNotEmpty)
        .join('   ');
    final tintColor = Theme.of(context).colorScheme.onSurface;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRect(
              child: Opacity(
                opacity: 0.07,
                child: Transform.rotate(
                  angle: -0.07,
                  child: _RepeatingRuneText(text: combinedText, color: tintColor),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _RepeatingRuneText extends StatelessWidget {
  final String text;
  final Color color;
  const _RepeatingRuneText({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final repeated = List.filled(60, text).join('   ');
    return OverflowBox(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 2000,
        height: 2000,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            children: [
              Text(
                repeated,
                style: TextStyle(
                  fontFamily: 'NotoSansOldTurkic',
                  fontSize: 30,
                  height: 2.4,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
