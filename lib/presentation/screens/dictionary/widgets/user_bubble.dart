import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/helpers/app_text_styles.dart';
import '../data/models/chat_models.dart';
import 'dictionary_colors.dart';

class UserBubble extends StatelessWidget {
  const UserBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(top: 8, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        decoration: BoxDecoration(
          color: context.dictTan,
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(14),
            topEnd: Radius.circular(14),
            bottomEnd: Radius.circular(14),
            bottomStart: Radius.circular(3),
          ),
        ),
        child: Text(
          message.text,
          style:
              AppTextStyles.titleSmall(color: context.dictPage, fontSize: 14),
        ),
      ),
    );
  }
}
