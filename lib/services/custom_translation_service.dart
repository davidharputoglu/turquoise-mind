import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/custom_translation_provider.dart';
import '../utils/json_path.dart';

/// Exécute un appel de traduction vers un fournisseur configuré
/// manuellement par le joueur, entièrement piloté par sa configuration
/// (endpoint, en-tête, corps, chemin de réponse).
class CustomTranslationService {
  CustomTranslationService._();

  static Future<String?> translateToTurkish(
    String text,
    CustomTranslationProvider provider,
  ) async {
    if (text.trim().isEmpty) return null;
    try {
      final escapedText = jsonEncode(text);
      final escapedTextNoQuotes = escapedText.substring(1, escapedText.length - 1);

      String fill(String template) {
        return template
            .replaceAll('{key}', provider.apiKey)
            .replaceAll('{text}', escapedTextNoQuotes)
            .replaceAll('{target}', 'tr');
      }

      final url = fill(provider.endpoint);
      final body = fill(provider.bodyTemplate);
      final headers = {'Content-Type': 'application/json'};
      if (provider.headerName.trim().isNotEmpty) {
        headers[provider.headerName.trim()] = fill(provider.headerValueTemplate);
      }

      final response = await http
          .post(Uri.parse(url), headers: headers, body: body)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) return null;

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final extracted = extractJsonPath(decoded, provider.responseJsonPath);
      return extracted is String ? extracted : null;
    } catch (_) {
      return null;
    }
  }
}
