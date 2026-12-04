import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nahawi/core/utils/constants/extensions/custom_error_snack_bar.dart';
import 'package:share_plus/share_plus.dart';

import '../data/data_source/chat_store.dart';
import '../data/data_source/dictionary_db.dart';
import '../data/models/chat_models.dart';
import '../data/models/dictionary_entry.dart';
import '../data/services/dictionary_installer.dart';
import '../data/services/dictionary_search_service.dart';
import '../data/services/keyword_service.dart';
import 'dictionary_state.dart';

/// Logic of the dictionary tab. The screen only reads [state] and calls the
/// methods below.
class DictionaryController extends GetxController {
  static DictionaryController get instance =>
      Get.isRegistered<DictionaryController>()
          ? Get.find<DictionaryController>()
          : Get.put(DictionaryController());

  DictionaryController({
    DictionaryInstaller? installer,
    KeywordService? keywords,
  })  : _installer = installer ?? DictionaryInstaller(),
        _keywords = keywords ?? KeywordService();

  final DictionaryInstaller _installer;
  final KeywordService _keywords;
  final DictionaryState state = DictionaryState();

  DictionaryDb? _db;
  DictionarySearchService? _search;
  ChatStore? _chats;

  @override
  void onInit() {
    super.onInit();
    _prepare();
  }

  @override
  void onClose() {
    _db?.close();
    _chats?.close();
    state.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------- setup

  Future<void> _prepare() async {
    state.status.value = DictionaryStatus.checking;
    try {
      if (await _installer.isInstalled()) {
        await _open();
      } else {
        state.status.value = DictionaryStatus.missing;
      }
    } catch (e) {
      log('Dictionary setup failed: $e', name: 'Dictionary');
      state.status.value = DictionaryStatus.error;
    }
  }

  Future<void> _open() async {
    _db = DictionaryDb(await _installer.dbPath());
    _search = DictionarySearchService(_db!);
    _chats = ChatStore(await _installer.chatsPath());
    _reloadSessions();
    state.status.value = DictionaryStatus.ready;
  }

  Future<void> install() async {
    state.status.value = DictionaryStatus.downloading;
    state.downloadProgress.value = 0;
    try {
      await _installer.install(
        onProgress: (p) => state.downloadProgress.value = p,
      );
      await _open();
    } catch (e) {
      log('Dictionary download failed: $e', name: 'Dictionary');
      state.status.value = DictionaryStatus.error;
    }
  }

  // ---------------------------------------------------------------- asking

  Future<void> ask(String raw) async {
    final question = raw.trim();
    final chats = _chats;
    final search = _search;
    if (question.isEmpty ||
        state.isThinking.value ||
        chats == null ||
        search == null) {
      return;
    }
    state.input.clear();
    state.isThinking.value = true;
    try {
      final sessionId = state.currentSessionId.value ??
          chats.createSession(_titleFrom(question));
      state.currentSessionId.value = sessionId;

      state.messages.add(chats.addMessage(sessionId, ChatRole.user, question));
      _scrollToEnd();

      final aiTerms = await _keywords.extract(question);
      final outcome = search.search(question, aiTerms: aiTerms ?? const []);

      // The key is stored, not the text, so saved chats follow the locale.
      final reply = chats.addMessage(
        sessionId,
        ChatRole.assistant,
        outcome.entries.isEmpty ? 'dictionaryNotFound' : '',
        entryIds: outcome.entries.map((e) => e.id).toList(),
        terms: outcome.terms,
        usedAi: aiTerms != null,
      );
      state.messages.add(reply.withEntries(outcome.entries));
      _reloadSessions();
    } catch (e) {
      log('Dictionary search failed: $e', name: 'Dictionary');
      state.messages.add(ChatMessage(
        id: -DateTime.now().millisecondsSinceEpoch,
        role: ChatRole.assistant,
        text: 'dictionaryError'.tr,
        createdAt: DateTime.now(),
      ));
    } finally {
      state.isThinking.value = false;
      _scrollToEnd();
    }
  }

  // ---------------------------------------------------------------- history

  void newChat() {
    state.currentSessionId.value = null;
    state.messages.clear();
    state.expanded.clear();
    _closeDrawer();
  }

  void openSession(ChatSession session) {
    final chats = _chats;
    final db = _db;
    if (chats == null || db == null) return;
    state.expanded.clear();
    state.currentSessionId.value = session.id;
    state.messages.assignAll(
      chats.messages(session.id).map(
            (m) => m.entryIds.isEmpty ? m : m.withEntries(db.byIds(m.entryIds)),
          ),
    );
    _closeDrawer();
    _scrollToEnd();
  }

  void deleteSession(ChatSession session) {
    _chats?.deleteSession(session.id);
    if (state.currentSessionId.value == session.id) newChat();
    _reloadSessions();
  }

  void openHistory() => state.scaffoldKey.currentState?.openDrawer();

  void _closeDrawer() {
    final scaffold = state.scaffoldKey.currentState;
    if (scaffold?.isDrawerOpen ?? false) scaffold!.closeDrawer();
  }

  void _reloadSessions() {
    final chats = _chats;
    if (chats != null) state.sessions.assignAll(chats.sessions());
  }

  /// Sessions grouped as today / yesterday / older, newest first.
  Map<String, List<ChatSession>> get groupedSessions {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final groups = <String, List<ChatSession>>{};
    for (final s in state.sessions) {
      final key = s.updatedAt.isAfter(today)
          ? 'dictionaryToday'.tr
          : s.updatedAt.isAfter(yesterday)
              ? 'dictionaryYesterday'.tr
              : 'dictionaryOlder'.tr;
      groups.putIfAbsent(key, () => []).add(s);
    }
    return groups;
  }

  // ---------------------------------------------------------------- entries

  String entryKey(ChatMessage m, DictionaryEntry e) => '${m.id}_${e.id}';

  bool isExpanded(ChatMessage m, DictionaryEntry e) =>
      state.expanded.contains(entryKey(m, e));

  void toggleExpanded(ChatMessage m, DictionaryEntry e) {
    final key = entryKey(m, e);
    if (!state.expanded.remove(key)) state.expanded.add(key);
  }

  String _formatted(DictionaryEntry e) =>
      '${e.headword}\n${e.text}\n\n— ${e.bookName}';

  Future<void> copyEntry(DictionaryEntry e) async {
    await Clipboard.setData(ClipboardData(text: _formatted(e)));
    Get.context?.showCustomErrorSnackBar('copied'.tr, isDone: true);
  }

  Future<void> shareEntry(DictionaryEntry e) =>
      SharePlus.instance.share(ShareParams(text: _formatted(e)));

  // ---------------------------------------------------------------- helpers

  String _titleFrom(String question) =>
      question.length <= 40 ? question : '${question.substring(0, 40)}…';

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = state.scroll;
      if (c.hasClients) {
        c.animateTo(
          c.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
