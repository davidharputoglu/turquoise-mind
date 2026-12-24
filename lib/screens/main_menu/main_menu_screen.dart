import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/localization/localization_manager.dart';
import '../../models/game_type.dart';
import '../../screens/connect4/connect4_screen.dart';
import '../../screens/crossword/crossword_screen.dart';
import '../../screens/hangman/hangman_screen.dart';
import '../../screens/mahjong/mahjong_placeholder_screen.dart';
import '../../screens/memory/memory_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/sudoku/sudoku_screen.dart';
import '../../screens/taquin/taquin_screen.dart';
import '../../widgets/rune_divider.dart';
import '../../widgets/rune_watermark_background.dart';

/// Écran titre de TurquoiseMind : logo, nom du jeu, mention obligatoire
/// de version/auteur, les 3 modes de jeu, et l'accès aux Paramètres.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  void _openGame(BuildContext context, GameType game) {
    Widget screen;
    switch (game) {
      case GameType.sudoku:
        screen = const SudokuScreen();
        break;
      case GameType.crossword:
        screen = const CrosswordScreen();
        break;
      case GameType.mahjong:
        screen = const MahjongPlaceholderScreen();
        break;
      case GameType.taquin:
        screen = const TaquinScreen();
        break;
      case GameType.memory:
        screen = const MemoryScreen();
        break;
      case GameType.connect4:
        screen = const Connect4Screen();
        break;
      case GameType.hangman:
        screen = const HangmanScreen();
        break;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);

    return Scaffold(
      body: RuneWatermarkBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ------------------------- Logo -------------------------
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 140,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.extension,
                          size: 96,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'TurquoiseMind',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t('main_menu.created_by'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const RuneDivider(),
                    const SizedBox(height: 24),

                    // --------------------- Boutons de jeu ---------------------
                    _GameMenuButton(
                      icon: Icons.grid_4x4,
                      label: t(GameType.sudoku.translationKey),
                      onTap: () => _openGame(context, GameType.sudoku),
                    ),
                    const SizedBox(height: 12),
                    _GameMenuButton(
                      icon: Icons.border_all,
                      label: t(GameType.crossword.translationKey),
                      onTap: () => _openGame(context, GameType.crossword),
                    ),
                    const SizedBox(height: 12),
                    _GameMenuButton(
                      icon: Icons.view_module,
                      label: t(GameType.mahjong.translationKey),
                      onTap: () => _openGame(context, GameType.mahjong),
                    ),
                    const SizedBox(height: 12),
                    _GameMenuButton(
                      icon: Icons.widgets,
                      label: t(GameType.taquin.translationKey),
                      onTap: () => _openGame(context, GameType.taquin),
                    ),
                    const SizedBox(height: 12),
                    _GameMenuButton(
                      icon: Icons.style,
                      label: t(GameType.memory.translationKey),
                      onTap: () => _openGame(context, GameType.memory),
                    ),
                    const SizedBox(height: 12),
                    _GameMenuButton(
                      icon: Icons.view_column,
                      label: t(GameType.connect4.translationKey),
                      onTap: () => _openGame(context, GameType.connect4),
                    ),
                    const SizedBox(height: 12),
                    _GameMenuButton(
                      icon: Icons.text_fields,
                      label: t(GameType.hangman.translationKey),
                      onTap: () => _openGame(context, GameType.hangman),
                    ),

                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SettingsScreen()),
                        );
                      },
                      icon: const Icon(Icons.settings),
                      label: Text(t('main_menu.settings')),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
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

class _GameMenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _GameMenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 28),
      label: Align(
        alignment: Alignment.centerLeft,
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(64),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    );
  }
}
