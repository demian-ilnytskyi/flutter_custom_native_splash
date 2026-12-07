import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class ProfileActionItem extends StatelessWidget {
  const ProfileActionItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.isLast = false,
    this.isLocked = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final bool isLast;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? context.customTheme.textText1Inverse;

    final disabledColor = context.customTheme.textText3Inverse;

    final item = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLocked ? () => context.pushNamed(KRoute.signUp.name) : onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              Icon(
                icon,
                size: 24.sp,
                color: isLocked
                    ? disabledColor.withValues(alpha: 0.5)
                    : themeColor.withValues(alpha: 0.7),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.text16.copyWith(
                    color: isLocked ? disabledColor : themeColor,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Icon(
                isLocked ? Symbols.lock : Symbols.chevron_right,
                size: 18.sp,
                color: isLocked
                    ? themeColor
                    : disabledColor.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        item,
        if (!isLast)
          Padding(
            padding: EdgeInsets.only(left: 56.w),
            child: Divider(
              height: 1,
              thickness: 1,
              color: context.customTheme.accentOpacityColors4,
            ),
          ),
      ],
    );
  }
}
