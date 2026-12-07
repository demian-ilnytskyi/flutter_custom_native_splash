import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class IndustryCardContainer extends StatelessWidget {
  const IndustryCardContainer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceGeneralLight25,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderLight100),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: child,
        ),
      );
}
