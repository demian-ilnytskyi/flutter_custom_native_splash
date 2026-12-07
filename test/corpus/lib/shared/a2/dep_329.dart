import 'package:flutter/material.dart';
import 'empty_stub.dart';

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
    this.textExpand = true,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.textAlign,
    this.customBorderRadius,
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
  final BorderRadius? customBorderRadius;
  final bool isLoading;
  final IconAlignment iconAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final bool enable;
  final bool textExpand;
  final TextAlign? textAlign;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final backgroundValue = background ?? newappcolor;
    final textStyleValue =
        textStyle ??
        TextStyles.font16w600Height15.copyWith(
          color: textColor ?? appColorWhite,
        );
    Widget textWidget = Text(text, style: textStyleValue, textAlign: textAlign);
    if (textPadding != null) {
      textWidget = Padding(padding: textPadding!, child: textWidget);
    }
    if (!textExpand) {
      textWidget = Expanded(child: textWidget);
    }
    final loadingSize =
        ((textStyleValue.fontSize ?? 0) * (textStyleValue.height ?? 1)) - 2;
    final child = icon == null
        ? textWidget
        : Row(
            crossAxisAlignment: crossAxisAlignment,
            mainAxisAlignment: mainAxisAlignment,
            spacing: iconSpacing ?? 12.w,
            children: [
              if (iconAlignment == IconAlignment.start) icon!,
              textWidget,
              if (iconAlignment == IconAlignment.end) icon!,
            ],
          );
    final borderColorValue = borderColor ?? backgroundValue;
    final button = TextButton(
      onPressed: isLoading || !enable
          ? null
          : () {
              onPressed?.call();
              if (onPressed != null) {
                FocusManager.instance.primaryFocus?.unfocus();
              }
            },
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius:
                customBorderRadius ??
                BorderRadiusGeometry.all(
                  Radius.circular(borderRadius ?? 200.r),
                ),
            side: BorderSide(
              width: borderWidth,
              color: isLoading
                  ? borderColorValue.withValues(alpha: 0.7)
                  : borderColorValue,
            ),
          ),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: expand
            ? const WidgetStatePropertyAll(Size(double.infinity, 0))
            : null,
        padding: WidgetStatePropertyAll(
          padding ?? EdgeInsets.symmetric(vertical: 12.h),
        ),
        backgroundColor: WidgetStatePropertyAll(
          isLoading ? backgroundValue.withValues(alpha: 0.7) : backgroundValue,
        ),
      ),
      child: isLoading
          ? Stack(
              alignment: AlignmentGeometry.center,
              children: [
                Opacity(opacity: 0, child: child),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16.w,
                  children: [
                    Text(
                      context.l10n.loading,
                      style: textStyleValue.copyWith(
                        fontSize: 14.sp,
                        height: 0.5,
                      ),
                    ),
                    SizedBox(
                      width: loadingSize.w,
                      height: loadingSize.h,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ],
                ),
              ],
            )
          : child,
    );
    if (enable) {
      return button;
    } else {
      return Opacity(opacity: 0.6, child: button);
    }
  }
}
