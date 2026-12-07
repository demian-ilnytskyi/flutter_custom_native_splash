import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DiscoverFilterBtn extends StatelessWidget {
  const DiscoverFilterBtn({
    required this.categoryType,
    super.key,
    this.onPressed,
    this.isSelected = false,
    this.selectedColor,
  });
  final String categoryType;
  final VoidCallback? onPressed;
  final bool isSelected;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? (isSelected ? theme.cleanWhite : Colors.black)
        : (isSelected ? (selectedColor ?? theme.primary500) : theme.accentBG2);
    final foregroundColor = isDark
        ? (isSelected ? Colors.black : theme.cleanWhite)
        : (isSelected ? theme.accentWhite : theme.textText1Inverse);
    final borderColor =
        isSelected ? backgroundColor : theme.accentOpacityColors10;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        disabledBackgroundColor: backgroundColor,
        disabledForegroundColor: foregroundColor,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        textStyle: AppTextStyle.bodySemi14.copyWith(
          color: foregroundColor,
          height: 1,
        ),
        minimumSize: Size(0, 32.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
          side: BorderSide(color: borderColor),
        ),
      ),
      onPressed: onPressed,
      child: Text(categoryType),
    );
  }
}
