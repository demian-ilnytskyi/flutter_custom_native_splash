import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class NotificationCheckbox extends StatelessWidget {
  const NotificationCheckbox({
    required this.title,
    required this.value,
    required this.onChanged,
    this.isLast = false,
    super.key,
  });

  final String title;
  final bool value;
  final ValueChanged<bool?> onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    // final isDark = Theme.of(context).brightness == Brightness.dark;
    // final cardColor = isDark ? const Color(0xFF2C2C2E) : Colors.white;
    final newAppColor = context.customTheme.primary500;
    // final borderColor = context.customTheme.accentOpacityColors4;

    // return Column(
    //   mainAxisSize: MainAxisSize.min,
    //   children: [
    return Material(
      color: Colors.transparent,
      child: CheckboxListTile(
        dense: true,
        value: value,
        visualDensity: VisualDensity.compact,
        activeColor: newAppColor,
        checkColor: Colors.white,
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return newAppColor;
          return Colors.transparent;
        }),
        title: Text(
          title,
          style: AppTextStyle.text16.copyWith(
            color: context.customTheme.textText1Inverse,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
        tileColor: Colors.transparent,
        selectedTileColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          return BorderSide(
            color: newAppColor,
            width: 1.5.w,
            strokeAlign: BorderSide.strokeAlignCenter,
          );
        }),
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4.r),
        ),
        checkboxScaleFactor: 1.2,
        controlAffinity: ListTileControlAffinity.trailing,
        onChanged: onChanged,
      ),
    );
    // if (!isLast)
    //   Divider(
    //     height: 1,
    //     thickness: 0.5,
    //     color: borderColor,
    //   ),
    //   ],
    // );
  }
}
