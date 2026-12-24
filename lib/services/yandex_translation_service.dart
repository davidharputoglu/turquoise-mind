import 'dart:convert';
import 'package:http/http.dart' as http;

/// Yandex Cloud Translate v2 — https://yandex.cloud/en/docs/translate/
/// Requiert un folderId en plus de la clé API.
class YandexTranslationService {
  YandexTranslationService._();
  static const String _endpoint =
      'https://translate.api.cloud.yandex.net/translate/v2/translate';

  static Future<String?> translateToTurkish(
    String text, {
    required String apiKey,
    required String folderId,
  }) async {
    if (text.trim().isEmpty || apiKey.trim().isEmpty || folderId.trim().isEmpty) {
      return null;
    }
    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Api-Key ${apiKey.trim()}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'folderId': folderId.trim(),
              'texts': [text],
              'targetLanguageCode': 'tr',
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final translations = decoded['translations'];
      if (translations is! List || translations.isEmpty) return null;
      return translations.first['text'] as String?;
    } catch (_) {
      return null;
    }
  }
}
