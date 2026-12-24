/// Fournisseur de traduction REST configuré manuellement par le joueur.
/// Placeholders : {key} (clé API), {text} (texte, échappé JSON), {target}
/// (toujours "tr" dans TurquoiseMind).
class CustomTranslationProvider {
  final String id;
  final String name;
  final String endpoint;
  final String apiKey;
  final String headerName;
  final String headerValueTemplate;
  final String bodyTemplate;
  final String responseJsonPath;

  const CustomTranslationProvider({
    required this.id,
    required this.name,
    required this.endpoint,
    required this.apiKey,
    required this.headerName,
    required this.headerValueTemplate,
    required this.bodyTemplate,
    required this.responseJsonPath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'endpoint': endpoint,
        'apiKey': apiKey,
        'headerName': headerName,
        'headerValueTemplate': headerValueTemplate,
        'bodyTemplate': bodyTemplate,
        'responseJsonPath': responseJsonPath,
      };

  factory CustomTranslationProvider.fromJson(Map<String, dynamic> json) {
    return CustomTranslationProvider(
      id: json['id'] as String,
      name: json['name'] as String,
      endpoint: json['endpoint'] as String,
      apiKey: json['apiKey'] as String,
      headerName: json['headerName'] as String? ?? '',
      headerValueTemplate: json['headerValueTemplate'] as String? ?? '',
      bodyTemplate: json['bodyTemplate'] as String,
      responseJsonPath: json['responseJsonPath'] as String,
    );
  }

  factory CustomTranslationProvider.blank() {
    return const CustomTranslationProvider(
      id: '',
      name: '',
      endpoint: 'https://votre-service.exemple/translate',
      apiKey: '',
      headerName: 'Authorization',
      headerValueTemplate: 'Bearer {key}',
      bodyTemplate: '{"q":"{text}","target":"{target}"}',
      responseJsonPath: 'translatedText',
    );
  }
}
