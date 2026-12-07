import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_9.dart';
import 'dep_8.dart';

class SettingsButton extends StatelessWidget {
  const SettingsButton(
      {super.key,
      required this.text,
      required this.onPressed,
      required this.iconName,
      this.color});

  final String text;
  final void Function() onPressed;
  final String iconName;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextButton(
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 12.h,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          backgroundColor:
              WidgetStatePropertyAll(color ?? AppColors.surfaceGeneralWhite),
        ),
        onPressed: onPressed,
        child: Row(
          spacing: 16.w,
          children: [
            SvgPicture.asset(
              'assets/svg/$iconName.svg',
              width: 24.w,
              height: 24.h,
              colorFilter: const ColorFilter.mode(
                  AppColors.stateDestructiveAccent, BlendMode.srcIn),
            ),
            Text(
              text,
              style: AppTextStyles.bodyMMedium
                  .copyWith(color: AppColors.stateDestructiveAccent),
            ),
          ],
        ),
      );
}
