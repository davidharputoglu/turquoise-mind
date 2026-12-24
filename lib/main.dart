import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'config/localization/localization_manager.dart';
import 'config/rune_themes/rune_theme_manager.dart';
import 'config/theme/theme_manager.dart';
import 'config/translation/translation_manager.dart';
import 'config/watermark/watermark_manager.dart';
import 'models/app_locale.dart';
import 'screens/main_menu/main_menu_screen.dart';
import 'services/app_update_service.dart';
import 'superwall_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeManager = ThemeManager();
  await themeManager.init();

  final watermarkManager = WatermarkManager();
  await watermarkManager.init();

  final translationManager = TranslationManager();
  await translationManager.init();

  final localizationManager = LocalizationManager();
  await localizationManager.init();

  final runeThemeManager = RuneThemeManager();
  await runeThemeManager.init();

  final updateService = AppUpdateService(localization: localizationManager);

  configureSuperwall();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeManager),
        ChangeNotifierProvider.value(value: watermarkManager),
        ChangeNotifierProvider.value(value: translationManager),
        ChangeNotifierProvider.value(value: localizationManager),
        ChangeNotifierProvider.value(value: runeThemeManager),
        ChangeNotifierProvider.value(value: updateService),
      ],
      child: const TurquoiseMindApp(),
    ),
  );

  // Vérifie et installe les mises à jour en arrière-plan, sans bloquer le menu.
  unawaited(updateService.start());
}

class TurquoiseMindApp extends StatelessWidget {
  const TurquoiseMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = context.watch<ThemeManager>();
    final localizationManager = context.watch<LocalizationManager>();

    return MaterialApp(
      title: 'TurquoiseMind',
      debugShowCheckedModeBanner: false,
      theme: themeManager.currentThemeData,
      locale: localizationManager.currentLocale.flutterLocale,
      supportedLocales: AppLocale.values.map((l) => l.flutterLocale).toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainMenuScreen(),
    );
  }
}
