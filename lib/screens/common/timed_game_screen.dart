import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/common/timed_game_controller.dart';
import '../../widgets/game_common.dart';

/// Enveloppe commune aux jeux simples (Taquin, Memory, 4 en ligne,
/// Pendu) : fournit le contrôleur, vérifie la sauvegarde existante, et
/// affiche le dialogue de fin de partie. L'écran alterne entre le
/// sélecteur de partie et le plateau de jeu selon [TimedGameController.hasActiveGame].
class TimedGameScreen<C extends TimedGameController> extends StatelessWidget {
  const TimedGameScreen({
    super.key,
    required this.createController,
    required this.pickerBuilder,
    required this.playBuilder,
    required this.resultTitle,
    required this.resultDetails,
  });

  final C Function(BuildContext context) createController;
  final Widget Function(BuildContext context, C controller, bool hasSavedGame)
      pickerBuilder;
  final Widget Function(BuildContext context, C controller) playBuilder;
  final String Function(BuildContext context, C controller) resultTitle;
  final List<String> Function(BuildContext context, C controller) resultDetails;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<C>(
      create: createController,
      child: _TimedGameBody<C>(
        pickerBuilder: pickerBuilder,
        playBuilder: playBuilder,
        resultTitle: resultTitle,
        resultDetails: resultDetails,
      ),
    );
  }
}

class _TimedGameBody<C extends TimedGameController> extends StatefulWidget {
  const _TimedGameBody({
    required this.pickerBuilder,
    required this.playBuilder,
    required this.resultTitle,
    required this.resultDetails,
  });

  final Widget Function(BuildContext context, C controller, bool hasSavedGame)
      pickerBuilder;
  final Widget Function(BuildContext context, C controller) playBuilder;
  final String Function(BuildContext context, C controller) resultTitle;
  final List<String> Function(BuildContext context, C controller) resultDetails;

  @override
  State<_TimedGameBody<C>> createState() => _TimedGameBodyState<C>();
}

class _TimedGameBodyState<C extends TimedGameController>
    extends State<_TimedGameBody<C>> {
  bool _resumeChecked = false;
  bool _hasSavedGame = false;
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = context.read<C>();
      final hasSaved = await controller.hasSavedGame();
      if (!mounted) return;
      setState(() {
        _hasSavedGame = hasSaved;
        _resumeChecked = true;
      });
    });
  }

  void _onPlayAgain(C controller) {
    setState(() {
      _dialogShown = false;
      _hasSavedGame = false;
    });
    controller.resetToMenu();
  }

  @override
  Widget build(BuildContext context) {
    if (!_resumeChecked) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final controller = context.watch<C>();

    if (controller.isCompleted) {
      if (!_dialogShown) {
        _dialogShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showGameCompletedDialog(
            context,
            title: widget.resultTitle(context, controller),
            details: widget.resultDetails(context, controller),
            score: controller.finalScore,
            onPlayAgain: () => _onPlayAgain(controller),
          );
        });
      }
    } else if (_dialogShown) {
      _dialogShown = false;
    }

    if (!controller.hasActiveGame) {
      return widget.pickerBuilder(context, controller, _hasSavedGame);
    }
    return widget.playBuilder(context, controller);
  }
}
