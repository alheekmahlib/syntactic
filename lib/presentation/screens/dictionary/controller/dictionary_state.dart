import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models/chat_models.dart';

enum DictionaryStatus { checking, missing, downloading, ready, error }

/// All observable state of the dictionary tab.
class DictionaryState {
  final Rx<DictionaryStatus> status = DictionaryStatus.checking.obs;
  final RxDouble downloadProgress = 0.0.obs;
  final RxBool isThinking = false.obs;
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxList<ChatSession> sessions = <ChatSession>[].obs;
  final RxnInt currentSessionId = RxnInt();

  /// Keys 'messageId_entryId' of the entries that are shown in full.
  final RxSet<String> expanded = <String>{}.obs;

  final TextEditingController input = TextEditingController();
  final ScrollController scroll = ScrollController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  void dispose() {
    input.dispose();
    scroll.dispose();
  }
}
