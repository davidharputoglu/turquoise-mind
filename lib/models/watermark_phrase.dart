import '../services/old_turkic_transliterator.dart';
class WatermarkPhrase {
  final String id, text;
  final bool isLocked;
  final String? turkishText;
  const WatermarkPhrase({required this.id, required this.text,
      this.isLocked = false, this.turkishText});
  String get runicText =>
      OldTurkicTransliterator.transliterate(turkishText ?? text);
  Map<String, dynamic> toJson() => {
    'id': id, 'text': text, 'isLocked': isLocked, 'turkishText': turkishText};
  factory WatermarkPhrase.fromJson(Map<String, dynamic> j) => WatermarkPhrase(
    id: j['id'] as String, text: j['text'] as String,
    isLocked: j['isLocked'] as bool? ?? false,
    turkishText: j['turkishText'] as String?);
}
