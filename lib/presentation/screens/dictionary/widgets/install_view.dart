import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/helpers/app_text_styles.dart';
import '../controller/dictionary_controller.dart';
import '../controller/dictionary_state.dart';
import 'dictionary_colors.dart';

/// Shown until dictionary.db is on the device.
class InstallView extends StatelessWidget {
  const InstallView({super.key, required this.controller});

  final DictionaryController controller;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Obx(() {
          final status = controller.state.status.value;
          final downloading = status == DictionaryStatus.downloading;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, size: 40, color: context.dictTan),
              const Gap(12),
              Text(
                'dictionaryInstallTitle'.tr,
                style: AppTextStyles.titleMedium(
                    color: context.dictBrown, fontSize: 18),
              ),
              const Gap(8),
              Text(
                status == DictionaryStatus.error
                    ? 'dictionaryInstallError'.tr
                    : 'dictionaryInstallBody'.tr,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleSmall(
                    color: context.dictBrown, fontSize: 13.5, height: 1.8),
              ),
              const Gap(18),
              if (downloading) ...[
                LinearProgressIndicator(
                  value: controller.state.downloadProgress.value,
                  color: context.dictBrown,
                  backgroundColor: context.dictChip,
                ),
                const Gap(8),
                Text('dictionaryInstalling'.tr,
                    style: AppTextStyles.titleSmall(
                        color: context.dictBrown, fontSize: 12)),
              ] else
                FilledButton(
                  onPressed: controller.install,
                  style: FilledButton.styleFrom(
                      backgroundColor: context.dictBrown),
                  child: Text(
                    'dictionaryInstallButton'.tr,
                    style: AppTextStyles.titleSmall(
                        color: context.dictPage, fontSize: 14),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
