import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_symbols_icons/symbols.dart';

class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({
    super.key,
    this.onPressed,
    this.invertInDark = true,
  });
  final VoidCallback? onPressed;
  final bool invertInDark;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsetsGeometry.only(top: 32.h),
      child: IconButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(
            isDark && invertInDark
                ? context.customTheme.accentWhite
                : context.customTheme.primary500,
          ),
          padding: WidgetStatePropertyAll(EdgeInsets.all(14.sp)),
          side: WidgetStatePropertyAll(
            BorderSide(
              width: 2.w,
              color: context.customTheme.accentOpacityColors12,
            ),
          ),
        ),
        icon: Icon(
          Symbols.add,
          color: isDark
              ? (invertInDark
                  ? context.customTheme.blackPrimary
                  : context.customTheme.accentWhite)
              : context.customTheme.accentWhite,
          size: 30.sp,
        ),
      ),
    );
  }
}
