import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/localization/localization_manager.dart';
import '../../models/game_type.dart';
import '../../widgets/rune_watermark_background.dart';

/// Placeholder pour le mode Mahjong — le vrai moteur (3 styles de
/// tuiles dont les runes turciques, 10 formes de disposition, highscore
/// runique) sera construit à l'Étape 7.
class MahjongPlaceholderScreen extends StatelessWidget {
  const MahjongPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    return Scaffold(
      appBar: AppBar(title: Text(t(GameType.mahjong.translationKey))),
      body: RuneWatermarkBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.view_module, size: 72),
                const SizedBox(height: 16),
                Text(
                  t('game.coming_soon'),
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  t('game.coming_soon_desc'),
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
