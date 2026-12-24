import 'dart:math';

/// Banque de mots du Pendu, une liste par langue de l'application.
/// Les mots sont stockés en majuscules, sans espaces, sans accents ni
/// signes (sauf les lettres propres à la langue : ç, ğ, İ, ñ...).
class HangmanWords {
  HangmanWords._();

  static final Random _random = Random();

  static const Map<String, String> _alphabets = {
    'fr': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    'en': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    'tr': 'ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ',
    'es': 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ',
    'pt': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    'it': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    'ar': 'اأبتثجحخدذرزسشصضطظعغفقكلمنهوية',
  };

  static const Map<String, List<String>> _words = {
    'fr': [
      'TURQUOISE',
      'RUNE',
      'SUDOKU',
      'MONTAGNE',
      'DRAPEAU',
      'EMPIRE',
      'HISTOIRE',
      'GRILLE',
      'VOYAGE',
      'SOLEIL',
      'RIVIERE',
      'JARDIN',
      'LIVRE',
      'ETOILE',
      'CHATEAU',
    ],
    'en': [
      'TURQUOISE',
      'RUNE',
      'SUDOKU',
      'MOUNTAIN',
      'FLAG',
      'EMPIRE',
      'HISTORY',
      'GRID',
      'JOURNEY',
      'SUN',
      'RIVER',
      'GARDEN',
      'BOOK',
      'STAR',
      'CASTLE',
    ],
    'tr': [
      'TURKUAZ',
      'RUN',
      'BULMACA',
      'BAYRAK',
      'TARİH',
      'DENİZ',
      'GÜNEŞ',
      'KİTAP',
      'YILDIZ',
      'NEHİR',
      'BAHÇE',
      'KALE',
      'ORMAN',
      'OKYANUS',
      'MÜZİK',
    ],
    'es': [
      'TURQUESA',
      'ACERTIJO',
      'BANDERA',
      'HISTORIA',
      'MONTAÑA',
      'JARDIN',
      'LIBRO',
      'ESTRELLA',
      'RIO',
      'SOL',
      'VIAJE',
      'CASTILLO',
      'MUSICA',
      'CIUDAD',
      'NUBE',
    ],
    'pt': [
      'TURQUESA',
      'ENIGMA',
      'BANDEIRA',
      'HISTORIA',
      'MONTANHA',
      'JARDIM',
      'LIVRO',
      'ESTRELA',
      'RIO',
      'SOL',
      'VIAGEM',
      'CASTELO',
      'MUSICA',
      'CIDADE',
      'NUVEM',
    ],
    'it': [
      'TURCHESE',
      'ENIGMA',
      'BANDIERA',
      'STORIA',
      'MONTAGNA',
      'GIARDINO',
      'LIBRO',
      'STELLA',
      'FIUME',
      'SOLE',
      'VIAGGIO',
      'CASTELLO',
      'MUSICA',
      'PAESE',
      'NUVOLA',
    ],
    'ar': [
      'كتاب',
      'قلم',
      'نجمة',
      'بحر',
      'شمس',
      'قمر',
      'جبل',
      'شجرة',
      'بيت',
      'ورد',
      'نهر',
      'قلب',
      'عين',
      'طريق',
      'سحاب',
    ],
  };

  /// Alphabet des lettres proposables pour une langue donnée.
  static String alphabetFor(String languageCode) =>
      _alphabets[languageCode] ?? _alphabets['fr']!;

  /// Tire un mot au hasard pour la langue donnée (repli : français).
  static String randomWord(String languageCode) {
    final list = _words[languageCode] ?? _words['fr']!;
    return list[_random.nextInt(list.length)];
  }
}
