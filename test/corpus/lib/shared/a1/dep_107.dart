import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_8.dart';

class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader(
      {required this.pageIndex,
      required this.title,
      required this.description,
      super.key});
  final int pageIndex;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8.h,
        children: [
          Text(title, style: AppTextStyles.h2),
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: pageIndex == 1 ? 0 : 32.w),
            child: Text(
              description,
              style: AppTextStyles.bodyM,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
}
