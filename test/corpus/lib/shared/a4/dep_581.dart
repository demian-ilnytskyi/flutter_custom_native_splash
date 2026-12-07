import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding,
    this.isCorrect = false,
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.width,
    this.height,
    this.margin,
    this.alignment,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final bool isCorrect;
  final Color? backgroundColor;
  final double? borderRadius;
  final BoxBorder? border;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      width: width ?? double.infinity,
      height: height,
      margin: margin,
      alignment: alignment,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? context.customTheme.cardBackground,
        borderRadius: BorderRadius.circular(borderRadius ?? KSize.kRadius10.r),
        border: border ??
            (isCorrect
                ? Border.all(
                    color: context.customTheme.correctBg,
                    width: 2.w,
                  )
                : null),
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: cardContent,
      );
    }

    return cardContent;
  }
}
