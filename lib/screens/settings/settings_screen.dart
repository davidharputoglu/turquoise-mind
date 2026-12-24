import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/localization/localization_manager.dart';
import '../../config/rune_themes/rune_theme_manager.dart';
import '../../config/theme/theme_manager.dart';
import '../../config/theme/theme_type.dart';
import '../../config/translation/translation_manager.dart';
import '../../config/watermark/watermark_manager.dart';
import '../../models/app_locale.dart';
import '../../models/built_in_translation_provider.dart';
import '../../models/color_palette.dart';
import '../../models/custom_translation_provider.dart';
import '../../models/rune_theme.dart';
import '../../services/app_update_service.dart';
import '../../superwall_setup.dart';
import '../legal/legal_screen.dart';
import '../../widgets/empire_emblem_banner.dart';
import '../../widgets/empire_flag_icon.dart';
import '../../widgets/rune_divider.dart';

/// Écran Paramètres complet : langue, thème visuel, filigrane runique,
/// traduction multi-fournisseurs, et thèmes de runes débloquables.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _phraseController = TextEditingController();
  bool _isTranslating = false;

  @override
  void dispose() {
    _phraseController.dispose();
    super.dispose();
  }

  Future<void> _addPhrase(
    WatermarkManager watermarkManager,
    TranslationManager translationManager,
  ) async {
    final text = _phraseController.text;
    if (text.trim().isEmpty) return;
    setState(() => _isTranslating = true);
    final turkish = await translationManager.translateToTurkish(text);
    setState(() => _isTranslating = false);
    await watermarkManager.addPhrase(text, turkishText: turkish);
    _phraseController.clear();
  }

  Future<void> _pickCustomSeed(
    BuildContext context,
    ThemeManager themeManager,
  ) async {
    final t = context.read<LocalizationManager>().t;
    const presets = {
      'Violet': Color(0xFF7C3AED),
      'Corail': Color(0xFFFB7185),
      'Émeraude': Color(0xFF10B981),
      'Bleu nuit': Color(0xFF1D4ED8),
      'Rose': Color(0xFFEC4899),
      'Ambre': Color(0xFFF59E0B),
    };
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t('theme.choose_base_color')),
          content: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: presets.entries.map((entry) {
              return GestureDetector(
                onTap: () async {
                  await themeManager.setCustomPalette(
                    ColorPalette.fromSeed(entry.value),
                  );
                  if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: entry.value,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(entry.key, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(t('common.cancel')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final localizationManager = context.watch<LocalizationManager>();
    final themeManager = context.watch<ThemeManager>();
    final watermarkManager = context.watch<WatermarkManager>();
    final translationManager = context.watch<TranslationManager>();
    final runeThemeManager = context.watch<RuneThemeManager>();
    final updateService = context.watch<AppUpdateService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t('settings.title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ============================ Langue ============================
          _SectionCard(
            title: t('settings.language_label'),
            icon: Icons.language,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppLocale.values.map((locale) {
                final selected = locale == localizationManager.currentLocale;
                return ChoiceChip(
                  label: Text(locale.nativeName),
                  selected: selected,
                  onSelected: (_) => localizationManager.setLocale(locale),
                );
              }).toList(),
            ),
          ),

          // ============================ Thème ============================
          _SectionCard(
            title: t('settings.appearance'),
            icon: Icons.palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    'theme.active_label',
                    args: {'name': t(themeManager.currentType.translationKey)},
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppThemeType.values.map((type) {
                    final selected = themeManager.currentType == type;
                    return ChoiceChip(
                      label: Text(t(type.translationKey)),
                      selected: selected,
                      onSelected: (_) {
                        if (type == AppThemeType.custom) {
                          _pickCustomSeed(context, themeManager);
                        } else {
                          themeManager.setThemeType(type);
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // ========================== Filigrane ==========================
          _SectionCard(
            title: t('watermark.section_title'),
            icon: Icons.gesture,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t('watermark.enable')),
                  value: watermarkManager.enabled,
                  onChanged: (value) => watermarkManager.setEnabled(value),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phraseController,
                        decoration: InputDecoration(
                          labelText: t('watermark.add_phrase_label'),
                          hintText: t('watermark.add_phrase_hint'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isTranslating
                          ? null
                          : () => _addPhrase(watermarkManager, translationManager),
                      child: _isTranslating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(t('watermark.add_button')),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...watermarkManager.phrases.map((phrase) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(phrase.text),
                    subtitle: Text(
                      phrase.turkishText != null
                          ? '${phrase.turkishText} → ${phrase.runicText}'
                          : phrase.runicText,
                      style: const TextStyle(fontFamily: 'NotoSansOldTurkic'),
                    ),
                    trailing: phrase.isLocked
                        ? Tooltip(
                            message: t('watermark.mandatory_tooltip'),
                            child: Icon(Icons.lock, color: theme.disabledColor),
                          )
                        : IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                watermarkManager.removePhrase(phrase.id),
                          ),
                  );
                }),
              ],
            ),
          ),

          // ========================== Traduction ==========================
          _SectionCard(
            title: t('translation.section_title'),
            icon: Icons.translate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t('translation.enable')),
                  subtitle: Text(t('translation.enable_subtitle')),
                  value: translationManager.enabled,
                  onChanged: (value) => translationManager.setEnabled(value),
                ),
                if (translationManager.enabled)
                  _TranslationProviderPicker(translationManager: translationManager),
              ],
            ),
          ),

          // ======================= Thèmes de runes =========================
          _SectionCard(
            title: t('rune_themes.title'),
            icon: Icons.auto_awesome,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('rune_themes.subtitle'),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.videogame_asset, size: 16, color: theme.disabledColor),
                    const SizedBox(width: 4),
                    Text(
                      '${runeThemeManager.totalRuneGamesPlayed}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.emoji_events, size: 16, color: theme.disabledColor),
                    const SizedBox(width: 4),
                    Text(
                      '${runeThemeManager.bestRuneScore}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const RuneDivider(),
                const SizedBox(height: 8),
                ...RuneTheme.all.map((runeTheme) {
                  final unlocked = runeThemeManager.isUnlocked(runeTheme);
                  final isActive = runeThemeManager.activeTheme.id == runeTheme.id;
                  final progress = runeThemeManager.progressToward(runeTheme);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: unlocked
                        ? runeTheme.accentColor.withValues(alpha: 0.15)
                        : theme.disabledColor.withValues(alpha: 0.05),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              EmpireFlagIcon(theme: runeTheme, width: 44, height: 30),
                              Positioned(
                                right: -6,
                                bottom: -6,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: theme.scaffoldBackgroundColor,
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: runeTheme.accentColor, width: 1.2),
                                  ),
                                  child: Text(
                                    '\u{10C34}',
                                    style: TextStyle(
                                      fontFamily: 'NotoSansOldTurkic',
                                      color: runeTheme.accentColor,
                                      fontSize: 11,
                                      height: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          title: Text(t(runeTheme.nameKey)),
                          subtitle: unlocked
                              ? (isActive ? Text(t('rune_themes.active')) : null)
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      runeTheme.unlockType == RuneUnlockType.gamesPlayed
                                          ? t(
                                              'rune_themes.unlock_by_completions',
                                              args: {
                                                'count': runeTheme.threshold.toString(),
                                              },
                                            )
                                          : t(
                                              'rune_themes.unlock_by_score',
                                              args: {
                                                'score': runeTheme.threshold.toString(),
                                              },
                                            ),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 4),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                      ),
                                    ),
                                  ],
                                ),
                          trailing: unlocked
                              ? (isActive
                                  ? const Icon(Icons.check_circle)
                                  : TextButton(
                                      onPressed: () =>
                                          runeThemeManager.setActiveTheme(runeTheme),
                                      child: Text(t('rune_themes.select')),
                                    ))
                              : const Icon(Icons.lock_outline),
                        ),
                        // Emblème détaillé, affiché uniquement pour le thème
                        // actif et seulement si une image a été fournie pour
                        // cet empire (voir EmpireEmblemBanner).
                        if (isActive) EmpireEmblemBanner(theme: runeTheme),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          // ====================== Highscore Runique =========================
          _SectionCard(
            title: t('rune_themes.highscore_title'),
            icon: Icons.emoji_events,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('rune_themes.highscore_subtitle'),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                if (runeThemeManager.highscores.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      t('rune_themes.highscore_empty'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                else
                  ...runeThemeManager.highscores.take(10).map((entry) {
                    // Convention : une clé par jeu, nommée d'après
                    // GameType.name (ex. highscore_game_sudoku).
                    final gameKey =
                        'rune_themes.highscore_game_${entry.game.name}';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.star, size: 20),
                      title: Text(t(gameKey)),
                      trailing: Text(
                        '${entry.score} ${t('rune_themes.highscore_points')}',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    );
                  }),
              ],
            ),
          ),

          // ============================ Upgrade ============================
          const SuperwallUpgradeButton(),

          // ======================== Mises à jour ========================
          if (updateService.enabled) _UpdateCard(service: updateService),

          // ========================== Légal / À propos ==========================
          _SectionCard(
            title: t('settings.legal'),
            icon: Icons.gavel,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LegalScreen()),
                );
              },
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(t('settings.legal_button')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte « Mises à jour » : état de la mise à jour automatique et bouton
/// pour vérifier maintenant (ou autoriser l'installation sur Android).
class _UpdateCard extends StatelessWidget {
  final AppUpdateService service;

  const _UpdateCard({required this.service});

  String _statusText(LocalizationManager l10n) {
    final t = l10n.t;
    final version = service.availableVersion ?? '';
    switch (service.state) {
      case UpdateState.disabled:
        return t('updates.auto_enabled');
      case UpdateState.idle:
        return t('updates.auto_enabled');
      case UpdateState.checking:
        return t('updates.checking');
      case UpdateState.downloading:
        return t('updates.downloading', args: {'version': version});
      case UpdateState.installing:
        return t('updates.installing', args: {'version': version});
      case UpdateState.readyToInstall:
        return t('updates.ready_on_quit', args: {'version': version});
      case UpdateState.needsPermission:
        return t('updates.permission_needed');
      case UpdateState.error:
        return t('updates.error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<LocalizationManager>();
    final t = l10n.t;
    final busy = service.state == UpdateState.checking ||
        service.state == UpdateState.downloading ||
        service.state == UpdateState.installing ||
        service.state == UpdateState.readyToInstall;

    return _SectionCard(
      title: t('updates.title'),
      icon: Icons.system_update,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _statusText(l10n),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          if (service.needsPermission)
            FilledButton.icon(
              onPressed: service.openInstallPermission,
              icon: const Icon(Icons.download_for_offline_outlined),
              label: Text(t('updates.allow')),
            )
          else
            OutlinedButton.icon(
              onPressed: busy ? null : service.checkNow,
              icon: const Icon(Icons.refresh),
              label: Text(t('updates.check_now')),
            ),
        ],
      ),
    );
  }
}

/// Carte de section réutilisable pour organiser l'écran Paramètres.
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Sélecteur de fournisseur de traduction (intégrés + personnalisés).
class _TranslationProviderPicker extends StatelessWidget {
  final TranslationManager translationManager;
  const _TranslationProviderPicker({required this.translationManager});

  Future<void> _editBuiltInKey(
    BuildContext context,
    BuiltInTranslationProvider provider,
  ) async {
    final t = context.read<LocalizationManager>().t;
    final keyController =
        TextEditingController(text: translationManager.apiKeyFor(provider));
    final folderController =
        TextEditingController(text: translationManager.yandexFolderId);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(provider.displayName),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('translation.free_tier_label', args: {'value': provider.freeTierDescription}),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (provider.isConversationalAi) ...[
                const SizedBox(height: 4),
                Text(
                  t('translation.conversational_ai_note'),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
              ],
              if (provider.hasTimeLimitedFreeTrial) ...[
                const SizedBox(height: 4),
                Text(
                  '⚠️ ${t('translation.time_limited_warning')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              ],
              if (provider.hasRegionalAccessCaveat) ...[
                const SizedBox(height: 4),
                Text(
                  '⚠️ ${t('translation.regional_caveat_warning')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: keyController,
                decoration: InputDecoration(labelText: t('translation.api_key_label')),
                obscureText: true,
              ),
              if (provider.requiresFolderId) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: folderController,
                  decoration:
                      InputDecoration(labelText: t('translation.folder_id_label')),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(t('common.cancel')),
            ),
            ElevatedButton(
              onPressed: () async {
                await translationManager.setApiKeyFor(provider, keyController.text);
                if (provider.requiresFolderId) {
                  await translationManager.setYandexFolderId(folderController.text);
                }
                await translationManager.selectBuiltIn(provider);
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: Text(t('translation.save_and_use')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addCustomProvider(BuildContext context) async {
    final t = context.read<LocalizationManager>().t;
    final blank = CustomTranslationProvider.blank();
    final nameCtrl = TextEditingController();
    final endpointCtrl = TextEditingController(text: blank.endpoint);
    final keyCtrl = TextEditingController();
    final headerNameCtrl = TextEditingController(text: blank.headerName);
    final headerValueCtrl = TextEditingController(text: blank.headerValueTemplate);
    final bodyCtrl = TextEditingController(text: blank.bodyTemplate);
    final responsePathCtrl = TextEditingController(text: blank.responseJsonPath);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t('translation.add_provider_dialog_title')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration:
                        InputDecoration(labelText: t('translation.provider_name_label')),
                  ),
                  TextField(
                    controller: endpointCtrl,
                    decoration: InputDecoration(
                      labelText: t('translation.endpoint_label'),
                      helperText: t('translation.endpoint_helper'),
                    ),
                  ),
                  TextField(
                    controller: keyCtrl,
                    decoration: InputDecoration(labelText: t('translation.api_key_label')),
                    obscureText: true,
                  ),
                  TextField(
                    controller: headerNameCtrl,
                    decoration:
                        InputDecoration(labelText: t('translation.header_name_label')),
                  ),
                  TextField(
                    controller: headerValueCtrl,
                    decoration: InputDecoration(
                      labelText: t('translation.header_value_label'),
                      helperText: t('translation.header_value_helper'),
                    ),
                  ),
                  TextField(
                    controller: bodyCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: t('translation.body_label'),
                      helperText: t('translation.body_helper'),
                    ),
                  ),
                  TextField(
                    controller: responsePathCtrl,
                    decoration: InputDecoration(
                      labelText: t('translation.response_path_label'),
                      helperText: t('translation.response_path_helper'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(t('common.cancel')),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final provider = CustomTranslationProvider(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: nameCtrl.text.trim(),
                  endpoint: endpointCtrl.text.trim(),
                  apiKey: keyCtrl.text.trim(),
                  headerName: headerNameCtrl.text.trim(),
                  headerValueTemplate: headerValueCtrl.text.trim(),
                  bodyTemplate: bodyCtrl.text.trim(),
                  responseJsonPath: responsePathCtrl.text.trim(),
                );
                await translationManager.addOrUpdateCustomProvider(provider);
                await translationManager.selectCustom(provider.id);
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: Text(t('translation.add_and_use')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocalizationManager>().t;
    final selectedBuiltIn = translationManager.selectedBuiltIn;
    final selectedCustomId = translationManager.selectedCustomId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...BuiltInTranslationProvider.values.map((provider) {
              final selected = selectedBuiltIn == provider;
              return ChoiceChip(
                label: Text(provider.displayName),
                selected: selected,
                onSelected: (_) => _editBuiltInKey(context, provider),
              );
            }),
            ...translationManager.customProviders.map((provider) {
              final selected = selectedCustomId == provider.id;
              return InputChip(
                label: Text(provider.name),
                selected: selected,
                onPressed: () => translationManager.selectCustom(provider.id),
                onDeleted: () => translationManager.removeCustomProvider(provider.id),
              );
            }),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: Text(t('translation.add_manual_provider')),
              onPressed: () => _addCustomProvider(context),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          translationManager.isConfigured
              ? t('translation.configured_ready')
              : t('translation.not_configured'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
