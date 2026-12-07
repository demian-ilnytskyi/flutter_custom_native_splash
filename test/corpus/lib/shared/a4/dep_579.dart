import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppBannerSwitcher extends StatelessWidget {
  const AppBannerSwitcher({
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.backgroundColor,
    super.key,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? icon;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(16.r),
        child: Semantics(
          label: title,
          toggled: value,
          enabled: true,
          button: true,
          child: Container(
            height: 72.h,
            decoration: BoxDecoration(
              color: backgroundColor ?? context.customTheme.primary500,
              borderRadius: BorderRadius.circular(16.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.w),
                    ),
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: icon,
                    ),
                  ),
                  SizedBox(width: 12.w),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.bodySemi16.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    color: value
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.5),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 16.w,
                    height: 16.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: value
                          ? backgroundColor ?? context.customTheme.primary500
                          : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
