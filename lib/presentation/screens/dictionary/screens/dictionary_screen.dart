import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/helpers/app_text_styles.dart';
import '../controller/dictionary_controller.dart';
import '../controller/dictionary_state.dart';
import '../widgets/answer_view.dart';
import '../widgets/dictionary_colors.dart';
import '../widgets/history_drawer.dart';
import '../widgets/input_bar.dart';
import '../widgets/install_view.dart';
import '../widgets/user_bubble.dart';
import '../widgets/welcome_view.dart';

/// The "المعجم" tab: a chat inside the section container. Layout only;
/// all logic is in [DictionaryController].
class DictionaryScreen extends StatelessWidget {
  DictionaryScreen({super.key});

  final DictionaryController ctrl = DictionaryController.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: ctrl.state.scaffoldKey,
      backgroundColor: Colors.transparent,
      drawerEnableOpenDragGesture: false,
      drawer: HistoryDrawer(controller: ctrl),
      body: Padding(
        // Keeps the input above the floating search button.
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        child: Container(
          decoration: BoxDecoration(
            color: context.dictBox,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  const Gap(46),
                  Expanded(child: _Body(controller: ctrl)),
                  Obx(() => ctrl.state.status.value == DictionaryStatus.ready
                      ? InputBar(controller: ctrl)
                      : const SizedBox.shrink()),
                ],
              ),
              PositionedDirectional(
                top: 0,
                end: 14,
                child: Container(
                  height: 32,
                  width: 107,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.all(Radius.circular(4))),
                  child: Text(
                    'dictionary'.tr,
                    style: AppTextStyles.titleSmall(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              PositionedDirectional(
                top: 8,
                start: 0,
                child: _HistoryButton(controller: ctrl),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.controller});

  final DictionaryController controller;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: controller.openHistory,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: context.dictChip,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'dictionaryConversations'.tr,
              style: AppTextStyles.titleSmall(
                  color: context.dictBrown, fontSize: 12),
            ),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: context.dictBrown),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.controller});

  final DictionaryController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state;
      switch (state.status.value) {
        case DictionaryStatus.checking:
          return const Center(child: CircularProgressIndicator());
        case DictionaryStatus.missing:
        case DictionaryStatus.downloading:
        case DictionaryStatus.error:
          return InstallView(controller: controller);
        case DictionaryStatus.ready:
          if (state.messages.isEmpty) {
            return WelcomeView(controller: controller);
          }
          return ListView.builder(
            controller: state.scroll,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: state.messages.length,
            itemBuilder: (_, i) {
              final message = state.messages[i];
              return message.isUser
                  ? UserBubble(message: message)
                  : AnswerView(controller: controller, message: message);
            },
          );
      }
    });
  }
}
