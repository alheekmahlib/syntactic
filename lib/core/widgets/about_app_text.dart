import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/helpers/app_text_styles.dart';
import 'widgets.dart';

class AboutAppText extends StatelessWidget {
  const AboutAppText({super.key});

  @override
  Widget build(BuildContext context) {
    return ExpansionTileCard(
      elevation: 0.0,
      initialElevation: 0.0,
      expandedTextColor:
          Theme.of(context).colorScheme.surface.withValues(alpha: .15),
      title: SizedBox(
        width: 100.0,
        child: Text(
          'aboutApp'.tr,
          style: AppTextStyles.heading2(
            color: Theme.of(context).primaryColorLight,
          ),
        ),
      ),
      baseColor: Theme.of(context).colorScheme.surface.withValues(alpha: .15),
      expandedColor:
          Theme.of(context).colorScheme.surface.withValues(alpha: .15),
      children: <Widget>[
        hDivider(context, width: MediaQuery.sizeOf(context).width * .5),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: OverflowBar(
            alignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                'aboutAppDetails'.tr,
                style: AppTextStyles.bodyMedium(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColorLight,
                ),
                textAlign: TextAlign.justify,
              ),
              const Gap(24),
              Column(
                children: List.generate(
                  5,
                  (index) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ('aboutAppTitle${index + 1}').tr,
                        style: AppTextStyles.bodySmall(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColorLight,
                        ),
                      ),
                      Text(('aboutApp${index + 1}').tr,
                          style: AppTextStyles.bodySmall(
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).primaryColorLight,
                          ),
                          textAlign: TextAlign.justify),
                      hDivider(context,
                          width: MediaQuery.sizeOf(context).width),
                      const Gap(16),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
