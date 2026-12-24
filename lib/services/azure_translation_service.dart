import 'dart:convert';
import 'package:http/http.dart' as http;

/// Microsoft Azure Translator — https://learn.microsoft.com/azure/ai-services/translator/
class AzureTranslationService {
  AzureTranslationService._();
  static const String _endpoint =
      'https://api.cognitive.microsofttranslator.com/translate';

  static Future<String?> translateToTurkish(
    String text, {
    required String apiKey,
  }) async {
    if (text.trim().isEmpty || apiKey.trim().isEmpty) return null;
    try {
      final uri = Uri.parse('$_endpoint?api-version=3.0&to=tr');
      final response = await http
          .post(
            uri,
            headers: {
              'Ocp-Apim-Subscription-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode([
              {'Text': text},
            ]),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! List || decoded.isEmpty) return null;
      final translations = decoded.first['translations'];
      if (translations is! List || translations.isEmpty) return null;
      return translations.first['text'] as String?;
    } catch (_) {
      return null;
    }
  }
}
