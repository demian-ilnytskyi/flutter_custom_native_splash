import 'dart:math' show max;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';
import 'dep_8.dart';

class PillTabBar extends StatelessWidget {
  const PillTabBar({
    super.key,
    required this.tabLabels,
    this.controller,
    this.onTap,
  });

  final List<String> tabLabels;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) => Column(
        spacing: 0,
        children: [
          IgnorePointer(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  height: MediaQuery.viewPaddingOf(context).top + 22.h,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFECECF3),
                        Color(0x00ECECF3),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(0, -10.h),
            child: Container(
              constraints: const BoxConstraints(minHeight: 50.0),
              height: max(50.0, 50.h),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w)
                    .copyWith(bottom: 2.h),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGeneralWhite,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(4.sp),
                    child: TabBar(
                      controller: controller,
                      onTap: onTap,
                      tabs: tabLabels
                          .map(
                            (label) => Tab(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  label,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      labelStyle: AppTextStyles.bodyMLabel,
                      unselectedLabelStyle: AppTextStyles.bodyMLabel,
                      unselectedLabelColor: AppColors.textPrimary,
                      labelColor: AppColors.textWhite,
                      labelPadding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: AppColors.brandUpperNav,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      indicatorColor: Colors.transparent,
                      indicatorWeight: 0,
                      dividerColor: Colors.transparent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}
