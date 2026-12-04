import '../dictionary_config.dart';
import '../data_source/dictionary_db.dart';
import '../models/dictionary_entry.dart';
import 'arabic_text.dart';
import 'light_stemmer.dart';

class SearchOutcome {
  const SearchOutcome({required this.entries, required this.terms});

  final List<DictionaryEntry> entries;

  /// Headword keys that matched.
  final List<String> terms;
}

/// Finds raw dictionary entries. The text is never changed or summarised.
/// Same steps as search() in tools/dictionary_db/search_demo.py.
class DictionarySearchService {
  DictionarySearchService(this._db);

  final DictionaryDb _db;

  static const Set<String> _stopWords = {
    'ما', 'ماذا', 'معني', 'معاني', 'كلمه', 'كلمات', 'لفظ', 'لفظه', 'الفرق',
    'فرق', 'بين', 'و', 'او', 'في', 'من', 'عن', 'هو', 'هي', 'هل', 'هذه',
    'هذا', 'جذر', 'اصل', 'مادة', 'مدخل', 'شرح', //
  };

  /// [aiTerms]: roots/words returned by the Worker (may be empty when the AI
  /// step is unavailable; then the words of the question are used).
  SearchOutcome search(String query, {List<String> aiTerms = const []}) {
    final queryWords =
        ArabicText.words(query).where((w) => !_stopWords.contains(w)).toList();
    final keys = (aiTerms.isNotEmpty ? aiTerms : queryWords)
        .map(ArabicText.headwordKey)
        .where((k) => k.isNotEmpty)
        .toSet()
        .toList();

    final entries = <DictionaryEntry>[];
    final used = <String>[];
    for (final key in keys) {
      final found = _resolve(key);
      for (final e in found.entries) {
        if (!entries.any((x) => x.id == e.id)) entries.add(e);
      }
      used.addAll(found.terms);
    }

    if (entries.isEmpty) {
      final loose = _db.fullText(
        queryWords.map(ArabicText.headwordKey).toList(),
        limit: DictionaryConfig.maxResults,
      );
      entries.addAll(loose);
    }

    return SearchOutcome(
      entries: entries.take(DictionaryConfig.maxResults).toList(),
      terms: used,
    );
  }

  /// Exact headword hits (at most 2 when the term is longer than 3 letters)
  /// plus the first root-like candidate (3 to 4 letters) that exists.
  SearchOutcome _resolve(String term) {
    final entries = <DictionaryEntry>[];
    final used = <String>[];

    final exact = _db.byHeadword(
      term,
      limit: term.length <= 3 ? DictionaryConfig.perTermResults : 2,
    );
    if (exact.isNotEmpty) {
      entries.addAll(exact);
      used.add(term);
    }

    if (term.length > 3 || exact.isEmpty) {
      for (final candidate in LightStemmer.candidates(term).skip(1)) {
        if (candidate.length > 4) continue;
        final hit = _db.byHeadword(
          candidate,
          limit: DictionaryConfig.perTermResults,
        );
        if (hit.isNotEmpty) {
          for (final e in hit) {
            if (!entries.any((x) => x.id == e.id)) entries.add(e);
          }
          used.add(candidate);
          break;
        }
      }
    }
    return SearchOutcome(entries: entries, terms: used);
  }
}
