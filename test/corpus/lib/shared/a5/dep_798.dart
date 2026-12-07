import 'package:flutter/material.dart';
import 'empty_stub.dart';

class AppText extends StatelessWidget {
  const AppText(
    this.titleText, {
    super.key,
    this.textColor,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  const AppText.blue(
    this.titleText, {
    super.key,
    this.textColor = appPrimaryColor,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  const AppText.white(
    this.titleText, {
    super.key,
    this.textColor = appColorWhite,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });
  final String titleText;
  final Color? textColor;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      titleText,
      style:
          style?.copyWith(color: textColor ?? appColorBlack) ??
          TextStyle(color: textColor ?? appColorBlack),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }
}
