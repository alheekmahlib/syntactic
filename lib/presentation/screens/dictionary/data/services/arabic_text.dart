/// Arabic text normalisation. Must stay identical to normalize() in
/// tools/dictionary_db/build_db.py (the database is built with that one).
class ArabicText {
  ArabicText._();

  static final RegExp _marks =
      RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');
  static final RegExp _nonWord = RegExp(r'[^\u0621-\u064A0-9a-zA-Z\s]');
  static final RegExp _spaces = RegExp(r'\s+');

  static const Map<String, String> _map = {
    'أ': 'ا',
    'إ': 'ا',
    'آ': 'ا',
    'ٱ': 'ا',
    'ى': 'ي',
    'ة': 'ه',
    'ؤ': 'و',
    'ئ': 'ي',
  };

  /// Removes tashkeel and tatweel, unifies alef/yaa/taa marbuta/hamza
  /// carriers, drops punctuation and collapses spaces.
  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.replaceAll(_marks, '').runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_map[ch] ?? ch);
    }
    return buffer
        .toString()
        .replaceAll(_nonWord, ' ')
        .replaceAll(_spaces, ' ')
        .trim();
  }

  /// Key used for headword lookup: normalised, without a leading "ال".
  static String headwordKey(String input) {
    final n = normalize(input);
    return (n.startsWith('ال') && n.length > 4) ? n.substring(2) : n;
  }

  static List<String> words(String input) {
    final n = normalize(input);
    return n.isEmpty ? const [] : n.split(' ');
  }
}
