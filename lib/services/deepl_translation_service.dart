import 'dart:convert';
import 'package:http/http.dart' as http;

/// DeepL — https://developers.deepl.com/docs
/// Les clés gratuites se terminent par ":fx" et utilisent un hôte différent.
class DeeplTranslationService {
  DeeplTranslationService._();

  static Future<String?> translateToTurkish(
    String text, {
    required String apiKey,
  }) async {
    final trimmedKey = apiKey.trim();
    if (text.trim().isEmpty || trimmedKey.isEmpty) return null;

    final isFreeKey = trimmedKey.endsWith(':fx');
    final host = isFreeKey ? 'api-free.deepl.com' : 'api.deepl.com';
    final uri = Uri.parse('https://$host/v2/translate');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Authorization': 'DeepL-Auth-Key $trimmedKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'text': [text],
              'target_lang': 'TR',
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
