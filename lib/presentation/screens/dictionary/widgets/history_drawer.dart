import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/helpers/app_text_styles.dart';
import '../controller/dictionary_controller.dart';
import 'dictionary_colors.dart';

/// Saved conversations, opened from the 'dictionaryConversations' button.
class HistoryDrawer extends StatelessWidget {
  const HistoryDrawer({super.key, required this.controller});

  final DictionaryController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.sizeOf(context).width * 0.78,
      backgroundColor: context.dictPage,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: controller.newChat,
                  style: FilledButton.styleFrom(
                    backgroundColor: context.dictBrown,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: Icon(Icons.add, color: context.dictPage),
                  label: Text(
                    'dictionaryNewChat'.tr,
                    style: AppTextStyles.titleSmall(
                        color: context.dictPage, fontSize: 14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                final groups = controller.groupedSessions;
                if (groups.isEmpty) {
                  return Center(
                    child: Text(
                      'dictionaryNoHistory'.tr,
                      style: AppTextStyles.titleSmall(
                          color: context.dictBrown.withValues(alpha: 0.6),
                          fontSize: 13),
                    ),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final group in groups.entries) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                        child: Text(
                          group.key,
                          style: AppTextStyles.titleSmall(
                              color: context.dictTan, fontSize: 12),
                        ),
                      ),
                      for (final session in group.value)
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          decoration: BoxDecoration(
                            color: session.id ==
                                    controller.state.currentSessionId.value
                                ? context.dictTan.withValues(alpha: 0.45)
                                : context.dictChip,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            dense: true,
                            onTap: () => controller.openSession(session),
                            title: Text(
                              session.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSmall(
                                  color: context.dictBrown, fontSize: 13.5),
                            ),
                            trailing: IconButton(
                              tooltip: 'dictionaryDeleteChat'.tr,
                              onPressed: () =>
                                  controller.deleteSession(session),
                              icon: Icon(Icons.delete_outline,
                                  size: 20,
                                  color:
                                      context.dictBrown.withValues(alpha: 0.6)),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
