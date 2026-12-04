import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';

bookCover(BuildContext context, {int? index, double? height, double? width}) {
  return SvgPicture.asset(
    index!.isEven ? 'assets/svg/book2.svg' : 'assets/svg/book1.svg',
    height: height,
    width: width,
  );
}
