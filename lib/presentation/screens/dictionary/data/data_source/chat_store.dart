import 'package:sqlite3/sqlite3.dart';

import '../models/chat_models.dart';

/// Saves conversations on the device. Assistant messages keep only entry ids.
class ChatStore {
  ChatStore(String path) : _db = sqlite3.open(path) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        updated_at INTEGER NOT NULL);
      CREATE TABLE IF NOT EXISTS messages(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL,
        role TEXT NOT NULL,
        text TEXT NOT NULL,
        entry_ids TEXT NOT NULL DEFAULT '',
        terms TEXT NOT NULL DEFAULT '',
        used_ai INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL);
      CREATE INDEX IF NOT EXISTS idx_messages_session ON messages(session_id);
    ''');
  }

  final Database _db;

  List<ChatSession> sessions() {
    final rows =
        _db.select('SELECT id, title, updated_at FROM sessions ORDER BY updated_at DESC');
    return rows
        .map((r) => ChatSession(
              id: r['id'] as int,
              title: r['title'] as String,
              updatedAt:
                  DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int),
            ))
        .toList();
  }

  int createSession(String title) {
    _db.execute('INSERT INTO sessions(title, updated_at) VALUES(?, ?)',
        [title, DateTime.now().millisecondsSinceEpoch]);
    return _db.lastInsertRowId;
  }

  void deleteSession(int id) {
    _db.execute('DELETE FROM messages WHERE session_id = ?', [id]);
    _db.execute('DELETE FROM sessions WHERE id = ?', [id]);
  }

  List<ChatMessage> messages(int sessionId) {
    final rows = _db.select(
        'SELECT * FROM messages WHERE session_id = ? ORDER BY id', [sessionId]);
    return rows.map(_toMessage).toList();
  }

  ChatMessage addMessage(
    int sessionId,
    ChatRole role,
    String text, {
    List<int> entryIds = const [],
    List<String> terms = const [],
    bool usedAi = false,
  }) {
    final now = DateTime.now();
    _db.execute(
      'INSERT INTO messages(session_id, role, text, entry_ids, terms, used_ai, created_at) '
      'VALUES(?, ?, ?, ?, ?, ?, ?)',
      [
        sessionId,
        role.name,
        text,
        entryIds.join(','),
        terms.join('\u001f'),
        usedAi ? 1 : 0,
        now.millisecondsSinceEpoch,
      ],
    );
    final id = _db.lastInsertRowId;
    _db.execute('UPDATE sessions SET updated_at = ? WHERE id = ?',
        [now.millisecondsSinceEpoch, sessionId]);
    return ChatMessage(
      id: id,
      role: role,
      text: text,
      createdAt: now,
      entryIds: entryIds,
      terms: terms,
      usedAi: usedAi,
    );
  }

  ChatMessage _toMessage(Row r) {
    final ids = (r['entry_ids'] as String);
    final terms = (r['terms'] as String);
    return ChatMessage(
      id: r['id'] as int,
      role: (r['role'] as String) == ChatRole.user.name
          ? ChatRole.user
          : ChatRole.assistant,
      text: r['text'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
      entryIds: ids.isEmpty ? const [] : ids.split(',').map(int.parse).toList(),
      terms: terms.isEmpty ? const [] : terms.split('\u001f'),
      usedAi: (r['used_ai'] as int) == 1,
    );
  }

  void close() => _db.close();
}
