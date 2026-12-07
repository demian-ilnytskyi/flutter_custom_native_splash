import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SlopeNameWidget extends StatelessWidget {
  const SlopeNameWidget({
    required this.level,
    super.key,
  });

  final SkillLevel level;

  @override
  Widget build(BuildContext context) => Row(
        spacing: 9.w,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 5.w),
            child: Container(
              width: 12.w,
              height: 12.w,
              decoration: BoxDecoration(
                color: level.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(level.title, style: AppTextStyles.bodyMSemibold),
              Text(level.description,
                  style: AppTextStyles.bodySMedium
                      .copyWith(color: AppColors.textTertiary)),
            ],
          ),
        ],
      );
}
