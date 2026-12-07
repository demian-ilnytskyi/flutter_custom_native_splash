import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class SvgImageWidget extends StatelessWidget {
  const SvgImageWidget(
    this.path, {
    required this.size,
    required this.color,
    this.fit = BoxFit.contain,
    this.height,
    this.width,
    super.key,
  });
  final double? width;
  final double? height;
  final double? size;
  final Color? color;
  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      path,
      width: width ?? size,
      height: height ?? size,
      fit: fit,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}
