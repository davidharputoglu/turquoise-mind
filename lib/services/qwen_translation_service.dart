import 'dart:convert';
import 'package:http/http.dart' as http;

/// Qwen (Alibaba Cloud Model Studio / DashScope), point d'accès
/// international, mode compatible OpenAI.
/// https://www.alibabacloud.com/help/en/model-studio/first-api-call-to-qwen
class QwenTranslationService {
  QwenTranslationService._();
  static const String _endpoint =
      'https://dashscope-intl.aliyuncs.com/compatible-mode/v1/chat/completions';
  static const String _model = 'qwen-plus';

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
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer ${apiKey.trim()}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {'role': 'user', 'content': _buildPrompt(text)},
              ],
            }),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty) return null;
      final content = choices.first['message']?['content'] as String?;
      return content?.trim();
    } catch (_) {
      return null;
    }
  }
}
