import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../models/watermark_phrase.dart';
import '../../services/local_storage_service.dart';

class WatermarkManager extends ChangeNotifier {
  static const String _enabledKey = 'watermark_enabled';
  static const List<WatermarkPhrase> _alwaysMandatory = [
    WatermarkPhrase(id: 'mandatory_allah', text: 'ALLAH', isLocked: true),
    WatermarkPhrase(id: 'mandatory_islam', text: 'ISLAM', isLocked: true),
  ];
  static const List<List<WatermarkPhrase>> _mandatoryGroups = [
    [WatermarkPhrase(id: 'mandatory_mohamet_sav', text: 'Mohamet S.A.V.', isLocked: true),
     WatermarkPhrase(id: 'mandatory_mohamed_sav', text: 'MOHAMED S.A.V.', isLocked: true)],
    [WatermarkPhrase(id: 'mandatory_turk_1', text: 'TURK', isLocked: true),
     WatermarkPhrase(id: 'mandatory_turk_2', text: 'TÜRK', isLocked: true)],
    [WatermarkPhrase(id: 'mandatory_turkiye_1', text: 'TURKIYE', isLocked: true),
     WatermarkPhrase(id: 'mandatory_turkiye_2', text: 'TÜRKIYE', isLocked: true)],
  ];
  static Set<String> get _managedIds => {
    ..._alwaysMandatory.map((p) => p.id),
    for (final g in _mandatoryGroups) ...g.map((p) => p.id),
  };

  final LocalStorageService _storage = LocalStorageService();
  final Random _random = Random();
  bool _enabled = false;
  List<WatermarkPhrase> _phrases = [];
  bool get enabled => _enabled;
  List<WatermarkPhrase> get phrases => List.unmodifiable(_phrases);

  Future<void> init() async {
    _enabled = (await _storage.readString(_enabledKey)) == 'true';
    final saved = await _storage.readWatermarkPhrasesJson();
    List<WatermarkPhrase> userPhrases = [];
    if (saved != null) {
      userPhrases = saved
          .map((e) => WatermarkPhrase.fromJson(e as Map<String, dynamic>))
          .where((p) => !_managedIds.contains(p.id))
          .toList();
    }
    final fromGroups = _mandatoryGroups
        .map((g) => g[_random.nextInt(g.length)])
        .toList();
    _phrases = [..._alwaysMandatory, ...fromGroups, ...userPhrases];
  }

  Future<void> setEnabled(bool v) async {
    _enabled = v;
    await _storage.writeString(_enabledKey, v.toString());
    notifyListeners();
  }
  Future<void> addPhrase(String text, {String? turkishText}) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    _phrases.add(WatermarkPhrase(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: cleaned,
      turkishText: turkishText?.trim().isEmpty == true ? null : turkishText,
    ));
    await _persist();
    notifyListeners();
  }
  Future<void> removePhrase(String id) async {
    _phrases.removeWhere((p) => p.id == id && !p.isLocked);
    await _persist();
    notifyListeners();
  }
  Future<void> _persist() async =>
      _storage.writeWatermarkPhrasesJson(_phrases.map((p) => p.toJson()).toList());
}
