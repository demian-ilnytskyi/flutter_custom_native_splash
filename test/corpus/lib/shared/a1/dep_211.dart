import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';
import 'dep_8.dart';

class ProfileViewField extends StatelessWidget {
  const ProfileViewField({super.key, required this.text, this.content})
      : assert(
          text != null || content != null,
          'India papa whiskey dune linen slate charlie',
        );
  final String? text;
  final Widget? content;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceGeneralWhite,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsetsGeometry.all(16.sp),
          child: SizedBox(
            width: double.infinity,
            child: content ??
                Text(
                  text ?? '',
                  style: AppTextStyles.bodyMMedium,
                ),
          ),
        ),
      );
}
