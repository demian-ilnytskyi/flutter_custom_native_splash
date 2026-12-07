import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.borderRadius,
    this.borderWidth = 0,
    this.textColor,
    super.key,
    this.borderColor,
    this.background,
    this.textStyle,
    this.padding,
    this.expand = true,
    this.enable = true,
    this.icon,
    this.iconSpacing,
    this.textPadding,
    this.iconAlignment = IconAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.loadingIndicatorColor,
  });
  final void Function()? onPressed;
  final String text;
  final Color? textColor;
  final double borderWidth;
  final Color? borderColor;
  final Color? background;
  final TextStyle? textStyle;
  final EdgeInsets? padding;
  final bool expand;
  final Widget? icon;
  final double? iconSpacing;
  final EdgeInsets? textPadding;
  final double? borderRadius;
  final bool isLoading;
  final IconAlignment iconAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final bool enable;
  final Color? loadingIndicatorColor;

  @override
  Widget build(BuildContext context) {
    final backgroundValue = background ?? context.customTheme.primary500;
    final textWidget = Text(
      text,
      style: (textStyle ?? AppTextStyle.bodyMedium18)
          .copyWith(color: textColor ?? context.customTheme.accentWhite),
    );
    final child = icon == null
        ? textWidget
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: mainAxisAlignment,
            spacing: iconSpacing ?? 12.w,
            children: [
              if (iconAlignment == IconAlignment.start) icon!,
              if (textPadding == null)
                textWidget
              else
                Padding(
                  padding: textPadding!,
                  child: textWidget,
                ),
              if (iconAlignment == IconAlignment.end) icon!,
            ],
          );
    final button = TextButton(
      onPressed: isLoading || !enable ? null : onPressed,
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.all(
              Radius.circular(borderRadius ?? 200.r),
            ),
            side: BorderSide(
              width: borderWidth,
              color: borderColor ?? backgroundValue,
            ),
          ),
        ),
        minimumSize: expand
            ? const WidgetStatePropertyAll(Size(double.infinity, 0))
            : null,
        padding: WidgetStatePropertyAll(
          padding ?? EdgeInsets.symmetric(vertical: 12.h),
        ),
        backgroundColor: WidgetStatePropertyAll(backgroundValue),
      ),
      child: isLoading
          ? Stack(
              alignment: AlignmentGeometry.center,
              children: [
                Opacity(opacity: 0, child: child),
                SizedBox(
                  width: 24.w,
                  height: 24.h,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? (textColor ?? context.customTheme.accentWhite)
                          : null,
                    ),
                  ),
                ),
              ],
            )
          : child,
    );
    if (enable) {
      return button;
    } else {
      return Opacity(
        opacity: 0.6,
        child: button,
      );
    }
  }
}
