import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSwitcher extends StatelessWidget {
  const AppSwitcher({
    required this.isActive,
    super.key,
    this.onChanged,
    this.enable = true,
  });

  final bool isActive;
  final void Function({required bool value})? onChanged;
  final bool enable;

  @override
  Widget build(BuildContext context) {
    final switcher = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: 36.w,
      padding: EdgeInsets.all(2.sp),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: isActive
            ? enable
                ? context.customTheme.secondary600
                : context.customTheme.secondary400
            : enable
                ? context.customTheme.accentOpacityColors8
                : context.customTheme.accentOpacityColors6,
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        alignment: isActive ? Alignment.centerRight : Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enable
                ? context.customTheme.cleanWhite
                : context.customTheme.fieldFill,
          ),
          child: SizedBox(
            width: 16.w,
            height: 16.h,
          ),
        ),
      ),
    );
    if (onChanged != null) {
      return GestureDetector(
        onTap: onChanged != null ? () => onChanged!(value: !isActive) : null,
        child: switcher,
      );
    } else {
      return switcher;
    }
  }
}
