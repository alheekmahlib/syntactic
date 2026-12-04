import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

extension SvgExtensionWithColor on Widget {
  Widget customSvgWithColor(String path,
      {double? height, double? width, Color? color}) {
    return SvgPicture.asset(
      path,
      width: width,
      height: height,
      colorFilter: ColorFilter.mode(
          color ?? Get.theme.colorScheme.primary, BlendMode.srcIn),
    );
  }

  Widget customSvgWithCustomColor(String path,
      {double? height, double? width, Color? color}) {
    return SvgPicture.asset(
      path,
      width: width,
      height: height,
      colorFilter: ColorFilter.mode(
          color ?? Theme.of(Get.context!).primaryColorLight,
          BlendMode.modulate),
    );
  }
}

extension SvgExtension on Widget {
  Widget customSvg(String path, {double? height, double? width}) {
    return SvgPicture.asset(
      path,
      width: width,
      height: height,
    );
  }
}

extension ContextSvgExtension on BuildContext {
  Widget customSvg(String path, {double? height, double? width}) {
    return SvgPicture.asset(
      path,
      width: width,
      height: height,
    );
  }
}
