import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/constants/extensions/svg_extensions.dart';
import '../../../../core/utils/constants/svg_constants.dart';
import '../../../../core/utils/helpers/app_text_styles.dart';
import '../controller/dictionary_controller.dart';
import 'dictionary_colors.dart';

/// Empty state: icon, title, subtitle and quick questions.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key, required this.controller});

  final DictionaryController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          const Gap(32),
          customSvg(SvgPath.svgAlmujamIcon, height: 80),
          const Gap(8),
          Text(
            'dictionaryAskTitle'.tr,
            style: AppTextStyles.titleLarge(
                color: context.dictBrown, fontSize: 16),
          ),
          const Gap(6),
          Text(
            'dictionaryAskSubtitle'.tr,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(
                color: context.dictBrown.withValues(alpha: 0.7), fontSize: 15),
          ),
          const Gap(26),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in [
                'dictionarySuggestion1'.tr,
                'dictionarySuggestion2'.tr,
                'dictionarySuggestion3'.tr,
                'dictionarySuggestion4'.tr,
              ])
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => controller.ask(q),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: context.dictChip,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      q,
                      style: AppTextStyles.titleSmall(
                          color: context.dictBrown, fontSize: 13),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
