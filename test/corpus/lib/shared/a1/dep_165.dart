import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class IndustryDistanceBadge extends StatelessWidget {
  const IndustryDistanceBadge({super.key, required this.distance});

  final String distance;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceGeneralLight50,
          borderRadius: BorderRadius.circular(6.r),
        ),
        child: Text(
          distance,
          style: AppTextStyles.bodyXSMedium
              .copyWith(color: AppColors.textSecondary),
        ),
      );
}
