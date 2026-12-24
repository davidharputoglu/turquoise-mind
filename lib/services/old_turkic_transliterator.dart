/// Translitération décorative latin → runes turciques anciennes (Göktürk).
/// Aucune lettre latine ne subsiste dans le résultat — exigence du créateur.
class OldTurkicTransliterator {
  OldTurkicTransliterator._();
  static const Map<String, String> _table = {
    'a': '\u{10C00}', 'à': '\u{10C00}', 'â': '\u{10C00}',
    'e': '\u{10C05}', 'é': '\u{10C05}', 'è': '\u{10C05}', 'ê': '\u{10C05}', 'ë': '\u{10C05}',
    'i': '\u{10C03}', 'î': '\u{10C03}', 'ï': '\u{10C03}', 'ı': '\u{10C03}',
    'o': '\u{10C06}', 'ô': '\u{10C06}', 'ö': '\u{10C07}',
    'u': '\u{10C06}', 'ù': '\u{10C06}', 'û': '\u{10C06}', 'ü': '\u{10C07}',
    'b': '\u{10C09}', 'c': '\u{10C32}', 'ç': '\u{10C32}',
    'd': '\u{10C11}', 'g': '\u{10C0D}', 'ğ': '\u{10C0D}',
    'j': '\u{10C16}', 'k': '\u{10C34}', 'q': '\u{10C34}',
    'l': '\u{10C1E}', 'm': '\u{10C22}', 'n': '\u{10C23}',
    'p': '\u{10C2F}', 'r': '\u{10C3A}', 's': '\u{10C3D}',
    'ş': '\u{10C41}', 't': '\u{10C43}', 'y': '\u{10C16}', 'z': '\u{10C14}',
    'f': '\u{10C2F}', 'h': '\u{10C0D}', 'v': '\u{10C09}',
    'w': '\u{10C09}', 'x': '\u{10C3D}',
  };
  static const String wordSeparator = '\u205A';
  static String transliterate(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).map((word) {
      final buf = StringBuffer();
      for (final c in word.toLowerCase().split('')) buf.write(_table[c] ?? c);
      return buf.toString();
    }).join(' $wordSeparator ');
  }
}
