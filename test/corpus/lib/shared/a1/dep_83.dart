import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ForgotPasswordTopBar extends StatelessWidget {
  const ForgotPasswordTopBar({super.key});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.all(8.sp)),
              backgroundColor: const WidgetStatePropertyAll(AppColors.blue200),
            ),
            icon: Icon(Icons.arrow_back, size: 24.sp),
          ),
          Padding(
            padding: EdgeInsets.only(top: 32.h),
            child: Logo(height: 64.h, width: 64.w),
          ),
          SizedBox(width: 40.sp),
        ],
      );
}
