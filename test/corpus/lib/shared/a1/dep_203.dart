import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class NotificationsTryAgain extends StatelessWidget {
  const NotificationsTryAgain(
      {super.key, required this.message, required this.onPressed});

  final String message;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceGeneralWhite,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8.h,
            children: [
              Text(
                message.isNotEmpty ? message : 'Maple topaz'.tr(),
                style: AppTextStyles.bodyM,
                textAlign: TextAlign.center,
              ),
              TextButton(
                  onPressed: onPressed,
                  child: Text('Foxtrot mike tango ambe'.tr())),
            ],
          ),
        ),
      );
}
