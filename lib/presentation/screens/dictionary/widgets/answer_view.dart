import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/helpers/app_text_styles.dart';
import '../controller/dictionary_controller.dart';
import '../data/models/chat_models.dart';
import 'dictionary_colors.dart';
import 'entry_card.dart';

/// The assistant side of the chat: a note (if any) and the entry cards.
class AnswerView extends StatelessWidget {
  const AnswerView({
    super.key,
    required this.controller,
    required this.message,
  });

  final DictionaryController controller;
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            // Notes are stored as keys (e.g. dictionaryNotFound), so .tr
            // renders them in the current locale.
            child: Text(
              message.text.tr,
              style: AppTextStyles.titleSmall(
                  color: context.dictBrown, fontSize: 14),
            ),
          ),
        for (final entry in message.entries)
          EntryCard(controller: controller, message: message, entry: entry),
        if (message.entries.isNotEmpty && !message.usedAi)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'dictionaryOfflineMode'.tr,
              style: AppTextStyles.titleSmall(
                  color: context.dictBrown.withValues(alpha: 0.5),
                  fontSize: 11),
            ),
          ),
      ],
    );
  }
}
