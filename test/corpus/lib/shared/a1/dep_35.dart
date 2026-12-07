import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onTap,
    required this.buttonText,
    this.isOutlined = false,
    this.backgroundColor,
    this.buttonState = ProgressButtonStateEnum.normal,
    this.buttonHeight = 48.0,
    this.leadingIcon,
    this.leadingSvgIcon,
    this.trailingIcon,
    this.trailingSvgIcon,
    this.icon,
    this.textColor,
    this.disableBackgroundColor,
    this.disableTextColor,
    this.border = BorderSide.none,
    this.padding,
  });

  final void Function()? onTap;
  final String? buttonText;
  final bool isOutlined;
  final Color? backgroundColor;
  final ProgressButtonStateEnum buttonState;
  final double buttonHeight;
  final IconData? leadingIcon;
  final String? leadingSvgIcon;
  final IconData? trailingIcon;
  final String? trailingSvgIcon;
  final Widget? icon;
  final Color? textColor;
  final Color? disableBackgroundColor;
  final Color? disableTextColor;
  final BorderSide border;
  final EdgeInsets? padding;

  void Function()? get onTapCall {
    switch (buttonState) {
      case ProgressButtonStateEnum.frozen:
      case ProgressButtonStateEnum.loading:
        return null;
      default:
        return onTap;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor =
        backgroundColor ?? AppColors.brandPrimaryButton;
    final textColorValue = !buttonState.isFrozen
        ? (textColor ??
            (effectiveBackgroundColor.computeLuminance() > 0.7
                ? AppColors.textPrimary
                : AppColors.textWhite))
        : (disableTextColor ?? AppColors.textInactive);
    final child = icon ??
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            buttonText!,
            style: AppTextStyles.bodyMMedium.copyWith(
              color: textColorValue,
            ),
          ),
        );
    return TextButton(
      onPressed: onTapCall,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          !buttonState.isFrozen
              ? (backgroundColor ?? AppColors.brandPrimaryButton)
              : (disableBackgroundColor ?? AppColors.surfaceGeneralNeutral400),
        ),
        padding: WidgetStatePropertyAll(
            padding ?? EdgeInsets.symmetric(horizontal: 36.w, vertical: 12.h)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(56.r), side: border),
        ),
      ),
      child: buttonState.isLoading
          ? Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 0, child: child),
                CircularProgressIndicator(
                  color: textColorValue,
                  constraints: BoxConstraints(
                      maxHeight: 22.h, minHeight: 22.h, minWidth: 22.w),
                ),
              ],
            )
          : child,
    );
  }
}
