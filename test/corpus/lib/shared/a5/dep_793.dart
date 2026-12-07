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
    this.textWidget,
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
  final Widget? textWidget;

  @override
  Widget build(BuildContext context) {
    final backgroundValue = background ?? blueColor;
    final textWidgetValue =
        textWidget ??
        Text(
          text,
          style:
              textStyle ??
              Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 15,
                color: textColor ?? appColorWhite,
              ),
        );
    final child = icon == null
        ? textWidgetValue
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: mainAxisAlignment,
            spacing: iconSpacing ?? 12,
            children: [
              if (iconAlignment == IconAlignment.start) icon!,
              if (textPadding == null)
                if (textWidget != null)
                  Flexible(child: textWidgetValue)
                else
                  textWidgetValue
              else
                Padding(padding: textPadding!, child: textWidget),
              if (iconAlignment == IconAlignment.end) icon!,
            ],
          );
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
            borderRadius: BorderRadiusGeometry.all(
              Radius.circular(borderRadius ?? 16),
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
          padding ?? const EdgeInsets.symmetric(vertical: 12),
        ),
        backgroundColor: WidgetStatePropertyAll(backgroundValue),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: isLoading
          ? Stack(
              alignment: AlignmentGeometry.center,
              children: [
                Opacity(opacity: 0, child: child),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: Center(child: CircularProgressIndicator()),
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
