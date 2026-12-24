import 'package:flutter/material.dart';
import '../models/rune_theme.dart';

/// Affiche l'emblème/blason détaillé d'un empire turc, en complément du
/// petit drapeau affiché dans la liste (voir [EmpireFlagIcon]).
///
/// Cherche `assets/images/flags/<id>_emblem.png` : si le fichier existe,
/// il est affiché en bannière ; sinon, ce widget n'affiche rien du tout
/// (`SizedBox.shrink()`), sans erreur ni espace vide disgracieux. Aucune
/// modification de code n'est nécessaire pour ajouter l'emblème d'un
/// autre empire plus tard : il suffit de déposer le fichier correspondant.
class EmpireEmblemBanner extends StatelessWidget {
  final RuneTheme theme;
  final double height;

  const EmpireEmblemBanner({super.key, required this.theme, this.height = 90});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          'assets/images/flags/${theme.id}_emblem.png',
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
