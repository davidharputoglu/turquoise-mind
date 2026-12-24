import 'package:flutter/material.dart';

enum AppLocale {
  french('fr', 'Français', isRtl: false),
  english('en', 'English', isRtl: false),
  turkish('tr', 'Türkçe', isRtl: false),
  spanish('es', 'Español', isRtl: false),
  portuguese('pt', 'Português', isRtl: false),
  arabic('ar', 'العربية', isRtl: true),
  italian('it', 'Italiano', isRtl: false);

  final String code, nativeName;
  final bool isRtl;
  const AppLocale(this.code, this.nativeName, {required this.isRtl});
  Locale get flutterLocale => Locale(code);
  static AppLocale fromCode(String? code) =>
      AppLocale.values.firstWhere((l) => l.code == code,
          orElse: () => AppLocale.french);
  static const AppLocale fallback = AppLocale.french;
}
