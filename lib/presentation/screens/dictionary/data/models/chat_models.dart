import 'dictionary_entry.dart';

enum ChatRole { user, assistant }

/// One message in a conversation. Assistant messages hold only references
/// (entry ids) to dictionary entries; the text shown is the raw dictionary text.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
    this.entryIds = const [],
    this.terms = const [],
    this.usedAi = false,
    this.entries = const [],
  });

  final int id;
  final ChatRole role;
  final String text;
  final DateTime createdAt;
  final List<int> entryIds;

  /// Search terms that matched (shown under the answer).
  final List<String> terms;

  /// true when the Cloudflare Worker produced the keywords.
  final bool usedAi;

  /// Loaded from the dictionary database, never stored in the chat history.
  final List<DictionaryEntry> entries;

  ChatMessage withEntries(List<DictionaryEntry> loaded) => ChatMessage(
        id: id,
        role: role,
        text: text,
        createdAt: createdAt,
        entryIds: entryIds,
        terms: terms,
        usedAi: usedAi,
        entries: loaded,
      );

  bool get isUser => role == ChatRole.user;
}

class ChatSession {
  const ChatSession({
    required this.id,
    required this.title,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final DateTime updatedAt;
}
