import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

bookCover(BuildContext context, {int? index, double? height, double? width}) {
  return SvgPicture.asset(
    index!.isEven ? 'assets/svg/book2.svg' : 'assets/svg/book1.svg',
    height: height,
    width: width,
  );
}
