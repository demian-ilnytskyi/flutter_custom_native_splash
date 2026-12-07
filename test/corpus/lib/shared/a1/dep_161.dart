import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_159.dart';

class ResortCommonCard extends StatelessWidget {
  const ResortCommonCard({
    required this.title,
    this.child,
    this.childPadding = 16,
    super.key,
    this.groupName,
    this.counter,
  });

  final String title;
  final String? groupName;
  final int? counter;
  final Widget? child;
  final double childPadding;

  @override
  Widget build(BuildContext context) {
    final titleWidget = Text(
      title.toUpperCase(),
      style: AppTextStyles.bodyXSBoldCaps
          .copyWith(height: 1, color: AppColors.textSecondary), //!!
    );
    return AppContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      titleWidget,
                      if (groupName != null) ...[
                        SizedBox(width: 8.w),
                        Flexible(
                          child: Text(
                            groupName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyXSBoldCaps.copyWith(
                              height: 1,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (counter != null) ...[
                  SizedBox(width: 8.w),
                  Container(
                    constraints:
                        BoxConstraints(minWidth: 20.w, minHeight: 20.h),
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimaryButton,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$counter',
                      style: AppTextStyles.bodyXSMedium.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(height: 2.h, color: AppColors.borderLight100),
          Padding(
            padding: EdgeInsets.all(childPadding.w).copyWith(top: 12.h),
            child: child,
          ),
        ],
      ),
    );
  }
}
