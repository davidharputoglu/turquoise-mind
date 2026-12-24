import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/localization/localization_manager.dart';
import '../../widgets/rune_divider.dart';
import '../../widgets/rune_watermark_background.dart';

/// Mention légale fixe de l'éditeur — identique dans toutes les langues,
/// ce n'est pas un texte à traduire mais une donnée factuelle.
const String _editorName = 'David HARPUTOGLU';
const String _contactEmail = 'kasparof57@gmail.com';

/// Écran "Légal & À propos" : mentions légales, clause de
/// non-responsabilité, licence d'utilisation et politique de
/// confidentialité, organisés en 4 onglets et traduits dans les 7
/// langues du jeu.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final theme = Theme.of(context);
    // Couleur de contraste déjà calculée pour l'AppBar (blanc ou noir
    // selon le thème actif) — réutilisée pour que le texte de l'onglet
    // sélectionné reste toujours lisible sur le fond coloré, quel que
    // soit le thème (Turquoise, Sombre, AMOLED, Personnalisé).
    final onAppBarColor = theme.appBarTheme.foregroundColor ?? Colors.white;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t('settings.legal')),
          bottom: TabBar(
            isScrollable: true,
            labelColor: onAppBarColor,
            unselectedLabelColor: onAppBarColor.withValues(alpha: 0.7),
            indicatorColor: onAppBarColor,
            tabs: [
              Tab(text: t('legal.tab_info')),
              Tab(text: t('legal.tab_disclaimer')),
              Tab(text: t('legal.tab_license')),
              Tab(text: t('legal.tab_privacy')),
            ],
          ),
        ),
        body: RuneWatermarkBackground(
          child: TabBarView(
            children: [
              _MentionsLegalesTab(t: t),
              _TextSectionTab(
                title: t('legal.disclaimer_title'),
                body: t('legal.disclaimer_text'),
              ),
              _TextSectionTab(
                title: t('legal.license_title'),
                body: t('legal.license_text'),
                leadingBadge: t('legal.license_copyright'),
              ),
              _PrivacyTab(t: t),
            ],
          ),
        ),
      ),
    );
  }
}

/// Onglet "Mentions légales" : éditeur, contact (avec lien e-mail
/// cliquable), et propriété intellectuelle.
class _MentionsLegalesTab extends StatelessWidget {
  final String Function(String, {Map<String, String>? args}) t;
  const _MentionsLegalesTab({required this.t});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('legal.mentions_legales_title'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          const RuneDivider(),
          const SizedBox(height: 12),
          _LabelValueRow(label: t('legal.editor_label'), value: _editorName),
          const SizedBox(height: 12),
          _LabelValueRow(
            label: t('legal.contact_label'),
            value: _contactEmail,
            isEmail: true,
          ),
          const SizedBox(height: 20),
          Text(t('legal.ip_label'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(t('legal.ip_text'), style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _LabelValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isEmail;
  const _LabelValueRow({required this.label, required this.value, this.isEmail = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 2),
        SelectableText(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isEmail ? theme.colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}

/// Onglet générique pour un texte long en plusieurs paragraphes
/// (Disclaimer, Licence) — [body] contient des paragraphes séparés par
/// des doubles sauts de ligne, respectés tels quels par le widget Text.
class _TextSectionTab extends StatelessWidget {
  final String title;
  final String body;
  final String? leadingBadge;
  const _TextSectionTab({required this.title, required this.body, this.leadingBadge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          const RuneDivider(),
          const SizedBox(height: 12),
          if (leadingBadge != null) ...[
            Text(
              leadingBadge!,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
          ],
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
        ],
      ),
    );
  }
}

/// Onglet "Confidentialité" : texte principal + encart distinct pour la
/// fonctionnalité optionnelle de traduction en ligne (désactivée par
/// défaut), mis en évidence pour rester bien visible.
class _PrivacyTab extends StatelessWidget {
  final String Function(String, {Map<String, String>? args}) t;
  const _PrivacyTab({required this.t});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('legal.privacy_title'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          const RuneDivider(),
          const SizedBox(height: 12),
          Text(
            t('legal.privacy_text'),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t('legal.privacy_translation_notice_title'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  t('legal.privacy_translation_notice_text'),
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
