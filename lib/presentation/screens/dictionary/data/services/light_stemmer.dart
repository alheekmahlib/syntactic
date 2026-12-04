/// A small light stemmer. It does not know the real root: it only builds a
/// list of likely stems, and the dictionary headword index decides which one
/// exists. Same rules as candidates() in tools/dictionary_db/search_demo.py.
class LightStemmer {
  LightStemmer._();

  static const List<String> _prefixes = [
    'وال', 'بال', 'كال', 'فال', 'لل', 'ال', 'و', 'ف', 'ب', 'ك', 'ل', 'س',
    'ي', 'ت', 'ن', 'ا', 'م', //
  ];
  static const List<String> _suffixes = [
    'ون', 'ين', 'ان', 'ات', 'ها', 'هم', 'هن', 'كم', 'نا', 'وا', 'يه', 'ه',
    'ي', 'ك', 'ا', 'ت', 'ن', //
  ];
  static const String _weak = 'اوي';

  static List<String> _derive(String stem) {
    final out = <String>[];
    if (stem.length == 3 && stem[1] == 'ا') {
      out..add('${stem[0]}و${stem[2]}')..add('${stem[0]}ي${stem[2]}');
    }
    if (stem.length == 4 && _weak.contains(stem[1])) {
      out.add(stem[0] + stem.substring(2));
    }
    if (stem.length == 4 && _weak.contains(stem[2])) {
      out.add(stem.substring(0, 2) + stem[3]);
    }
    if (stem.length == 5 && stem[0] == 'ا' && _weak.contains(stem[3])) {
      out.add(stem.substring(1, 3) + stem[4]);
    }
    if (stem.length >= 6 && stem.startsWith('است')) {
      out.add(stem.substring(3));
    }
    return out;
  }

  /// Candidate stems for [word], the word itself first, then the ones closest
  /// to a three-letter root.
  static List<String> candidates(String word) {
    final out = <String>[word];

    void add(String c) {
      if (c.length < 2 || out.contains(c)) return;
      out.add(c);
      for (final d in _derive(c)) {
        add(d);
      }
    }

    for (final d in _derive(word)) {
      add(d);
    }
    for (final p in ['', ..._prefixes]) {
      if (!word.startsWith(p) || word.length - p.length < 2) continue;
      final rest = word.substring(p.length);
      for (final s in ['', ..._suffixes]) {
        if (s.isNotEmpty && (!rest.endsWith(s) || rest.length - s.length < 2)) {
          continue;
        }
        add(s.isEmpty ? rest : rest.substring(0, rest.length - s.length));
      }
    }

    final tail = out.sublist(1);
    final order = <String, int>{
      for (var i = 0; i < tail.length; i++) tail[i]: i,
    };
    tail.sort((a, b) {
      final byLength = (a.length - 3).abs().compareTo((b.length - 3).abs());
      return byLength != 0 ? byLength : order[a]!.compareTo(order[b]!);
    });
    return [out.first, ...tail];
  }
}
