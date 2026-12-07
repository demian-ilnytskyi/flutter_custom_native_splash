import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class AppSwitcher extends StatelessWidget {
  const AppSwitcher({
    super.key,
    required this.isActive,
    this.onChanged,
  });

  final bool isActive;
  final void Function(bool)? onChanged;

  @override
  Widget build(BuildContext context) {
    final switcher = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: 48.w,
      padding: EdgeInsets.all(2.sp),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color:
            isActive ? AppColors.textSystemCta : AppColors.surfaceGeneralBg50,
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        alignment: isActive ? Alignment.centerRight : Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white,
          ),
          child: SizedBox(
            width: 20.w,
            height: 20.h,
          ),
        ),
      ),
    );
    if (onChanged != null) {
      return GestureDetector(
        onTap: onChanged != null ? () => onChanged!(!isActive) : null,
        child: switcher,
      );
    } else {
      return switcher;
    }
  }
}
