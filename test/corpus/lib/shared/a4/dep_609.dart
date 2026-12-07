import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_symbols_icons/symbols.dart';

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.onPressed,
    required this.text,
    super.key,
    this.icon,
    this.enable = true,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
  });
  final String text;
  final void Function()? onPressed;
  final Widget? icon;
  final bool enable;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedTextColor = textColor ??
        (enable
            ? context.customTheme.textText1Inverse
            : context.customTheme.textText2Inverse);
    final resolvedBackground = backgroundColor ??
        (enable
            ? context.customTheme.accentOpacityColors6
            : context.customTheme.accentOpacityColors4);
    return AppButton(
      text: text,
      onPressed: onPressed,
      icon: icon ??
          Icon(
            Symbols.chevron_right,
            size: 20.sp,
            color: iconColor ??
                (isDark
                    ? context.customTheme.accentWhite
                    : context.customTheme.textText1Inverse),
          ),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      padding: EdgeInsets.all(16.sp),
      iconAlignment: IconAlignment.end,
      textStyle: AppTextStyle.bodySemi16,
      enable: enable,
      textColor: resolvedTextColor,
      borderRadius: 16.r,
      background: resolvedBackground,
    );
  }
}
