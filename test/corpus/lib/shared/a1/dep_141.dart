import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_142.dart';

class ItineraryEmptyState extends StatelessWidget {
  const ItineraryEmptyState({
    super.key,
    required this.iconAsset,
    required this.title,
    required this.subtitle,
  });

  final String iconAsset;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceGeneralWhite,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 40.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 113.w,
                child: Row(
                  children: [
                    Expanded(
                      child: SafeDottedLine(
                        lineThickness: 1.h,
                        dashLength: 6.w,
                        dashColor: AppColors.borderLight100,
                        dashGapLength: 4.w,
                        dashRadius: 64.r,
                        alignment: WrapAlignment.end,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                          color: AppColors.black, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: SvgPicture.asset(
                        iconAsset,
                        width: 20.w,
                        height: 20.h,
                        colorFilter: ColorFilter.mode(
                            AppColors.white, BlendMode.srcATop),
                      ),
                    ),
                    Expanded(
                      child: SafeDottedLine(
                        lineThickness: 1.h,
                        dashLength: 6.w,
                        dashColor: AppColors.borderLight100,
                        dashGapLength: 4.w,
                        dashRadius: 64.r,
                        alignment: WrapAlignment.start,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLMedium
                    .copyWith(color: AppColors.graphicContrast),
              ),
              SizedBox(height: 8.h),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMMedium
                    .copyWith(color: AppColors.graphicNeutral),
              ),
            ],
          ),
        ),
      );
}
