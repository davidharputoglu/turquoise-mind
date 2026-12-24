/// Extrait une valeur d'une structure JSON décodée à partir d'un chemin
/// texte simple (notation pointée + `[index]`), utilisé par le
/// fournisseur de traduction "Personnalisé" pour s'adapter à n'importe
/// quelle API REST. Retourne `null` si le chemin ne correspond à rien.
dynamic extractJsonPath(dynamic json, String path) {
  if (path.trim().isEmpty) return null;
  dynamic current = json;

  for (final rawSegment in path.split('.')) {
    if (current == null) return null;
    final match = RegExp(r'^([^\[\]]*)((?:\[\d+\])*)$').firstMatch(rawSegment);
    if (match == null) return null;

    final key = match.group(1)!;
    final indices = RegExp(r'\[(\d+)\]')
        .allMatches(match.group(2) ?? '')
        .map((m) => int.parse(m.group(1)!));

    if (key.isNotEmpty) {
      if (current is! Map) return null;
      current = current[key];
    }
    for (final index in indices) {
      if (current is! List || index >= current.length) return null;
      current = current[index];
    }
  }
  return current;
}
