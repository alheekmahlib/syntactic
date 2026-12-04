import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/helpers/app_text_styles.dart';
import '../controller/dictionary_controller.dart';
import 'dictionary_colors.dart';

class InputBar extends StatelessWidget {
  const InputBar({super.key, required this.controller});

  final DictionaryController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
      decoration: BoxDecoration(
        color: context.dictPage,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.dictTan, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.state.input,
              textInputAction: TextInputAction.send,
              onSubmitted: controller.ask,
              minLines: 1,
              maxLines: 3,
              style: AppTextStyles.titleSmall(
                  color: context.dictText, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'dictionaryInputHint'.tr,
                hintStyle: AppTextStyles.titleSmall(
                    color: context.dictTan, fontSize: 14),
                border: InputBorder.none,
              ),
            ),
          ),
          Obx(
            () => controller.state.isThinking.value
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    onPressed: () =>
                        controller.ask(controller.state.input.text),
                    style: IconButton.styleFrom(
                      backgroundColor: context.dictBrown,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: Icon(Icons.arrow_upward_rounded,
                        color: context.dictPage, size: 20),
                  ),
          ),
        ],
      ),
    );
  }
}
