import 'package:sqlite3/sqlite3.dart';

import '../models/dictionary_entry.dart';

/// Read-only access to dictionary.db (built by tools/dictionary_db/build_db.py).
class DictionaryDb {
  DictionaryDb(String path)
      : _db = sqlite3.open(path, mode: OpenMode.readOnly);

  final Database _db;

  static const String _select =
      'SELECT e.id, b.name AS book, e.headword, e.text FROM entries e '
      'JOIN books b ON b.id = e.book_id';

  DictionaryEntry _toEntry(Row r) => DictionaryEntry(
        id: r['id'] as int,
        bookName: r['book'] as String,
        headword: r['headword'] as String,
        text: r['text'] as String,
      );

  /// Entries whose normalised headword equals [key], best book first.
  List<DictionaryEntry> byHeadword(String key, {required int limit}) {
    final rows = _db.select(
      '$_select WHERE e.headword_norm = ? ORDER BY b.priority, e.id LIMIT ?',
      [key, limit],
    );
    return rows.map(_toEntry).toList();
  }

  /// Ranked full-text search over the (normalised) entry bodies.
  /// Tries all words (AND) first, then any word (OR).
  List<DictionaryEntry> fullText(List<String> words, {required int limit}) {
    final usable = words.where((w) => w.length > 1).toList();
    if (usable.isEmpty) return const [];
    for (final joiner in [' AND ', ' OR ']) {
      final match = usable.map((w) => '"$w"').join(joiner);
      final ids = _db
          .select(
            'SELECT rowid FROM entries_fts WHERE entries_fts MATCH ? '
            'ORDER BY rank LIMIT ?',
            [match, limit],
          )
          .map((r) => r['rowid'] as int)
          .toList();
      if (ids.isNotEmpty) return byIds(ids);
    }
    return const [];
  }

  /// Entries by id, in the order of [ids].
  List<DictionaryEntry> byIds(List<int> ids) {
    final out = <DictionaryEntry>[];
    for (final id in ids) {
      final rows = _db.select('$_select WHERE e.id = ?', [id]);
      if (rows.isNotEmpty) out.add(_toEntry(rows.first));
    }
    return out;
  }

  void close() => _db.close();
}
