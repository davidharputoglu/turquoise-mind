import 'dart:convert';
import 'package:http/http.dart' as http;

/// Google Gemini — https://ai.google.dev/gemini-api/docs
/// Traduction obtenue via instruction stricte plutôt qu'un moteur dédié.
class GeminiTranslationService {
  GeminiTranslationService._();
  static const String _model = 'gemini-2.5-flash';

  static String _buildPrompt(String text) {
    return 'Traduis le texte suivant en turc. Réponds uniquement avec la '
        'traduction, sans guillemets, sans explication, sans aucun texte '
        'additionnel. Texte à traduire : "$text"';
  }

  static Future<String?> translateToTurkish(
    String text, {
    required String apiKey,
  }) async {
    if (text.trim().isEmpty || apiKey.trim().isEmpty) return null;
    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$apiKey',
      );
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': _buildPrompt(text)},
                  ],
                },
              ],
            }),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final candidates = decoded['candidates'];
      if (candidates is! List || candidates.isEmpty) return null;
      final parts = candidates.first['content']?['parts'];
      if (parts is! List || parts.isEmpty) return null;
      final result = parts.first['text'] as String?;
      return result?.trim();
    } catch (_) {
      return null;
    }
  }
}
