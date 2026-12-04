import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/helpers/app_text_styles.dart';
import '../controller/dictionary_controller.dart';
import '../data/models/chat_models.dart';
import '../data/models/dictionary_entry.dart';
import '../data/services/bracket_parser.dart';
import 'dictionary_colors.dart';

/// One raw dictionary entry. The text is shown exactly as stored.
class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.controller,
    required this.message,
    required this.entry,
  });

  static const int _previewChars = 450;

  final DictionaryController controller;
  final ChatMessage message;
  final DictionaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final long = entry.text.length > _previewChars;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      decoration: BoxDecoration(
        color: context.dictPage,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.dictChip),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: context.dictChip,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  entry.bookName,
                  style: AppTextStyles.titleSmall(
                      color: context.dictBrown, fontSize: 12),
                ),
              ),
              Text(
                entry.headword,
                style: AppTextStyles.titleMedium(
                    color: context.dictBrown, fontSize: 16),
              ),
            ],
          ),
          const Gap(6),
          Obx(() {
            final open = controller.isExpanded(message, entry);
            final shown = (open || !long)
                ? entry.text
                : '${entry.text.substring(0, _previewChars)}…';
            final base = AppTextStyles.bodyMedium(
                color: context.dictText, fontSize: 17, height: 1.9);
            final bracket = base.copyWith(color: context.dictBracket);
            return SelectableText.rich(
              TextSpan(
                children: [
                  for (final seg in parseBracketSegments(shown))
                    TextSpan(
                      text: seg.text,
                      style: seg.inBrackets ? bracket : base,
                    ),
                ],
              ),
            );
          }),
          const Gap(4),
          Row(
            children: [
              if (long)
                Obx(() => _Action(
                      label: controller.isExpanded(message, entry)
                          ? 'dictionaryShowLess'.tr
                          : 'dictionaryShowFull'.tr,
                      onTap: () => controller.toggleExpanded(message, entry),
                    )),
              _Action(
                label: 'copyText'.tr,
                onTap: () => controller.copyEntry(entry),
              ),
              _Action(
                label: 'dictionaryShare'.tr,
                onTap: () => controller.shareEntry(entry),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: AppTextStyles.titleSmall(color: context.dictTan, fontSize: 12.5),
      ),
    );
  }
}
