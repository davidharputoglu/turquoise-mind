import 'dart:convert';
import 'package:http/http.dart' as http;

/// Google Cloud Translation (édition Basic, v2) — https://cloud.google.com/translate/docs/basic/translating-text
class GoogleTranslationService {
  GoogleTranslationService._();
  static const String _endpoint =
      'https://translation.googleapis.com/language/translate/v2';

  static Future<String?> translateToTurkish(
    String text, {
    required String apiKey,
  }) async {
    if (text.trim().isEmpty || apiKey.trim().isEmpty) return null;
    try {
      final uri = Uri.parse('$_endpoint?key=$apiKey');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode({
              'q': [text],
              'target': 'tr',
              'format': 'text',
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final translations = decoded['data']?['translations'];
      if (translations is! List || translations.isEmpty) return null;
      return translations.first['translatedText'] as String?;
    } catch (_) {
      return null;
    }
  }
}
