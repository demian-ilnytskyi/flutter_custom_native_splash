import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_24.dart';
import 'dep_86.dart';

class LiftTypeTile extends StatelessWidget {
  const LiftTypeTile(
      {required this.type, required this.isActive, this.onSelect, super.key});
  final LiftTypes type;
  final bool isActive;
  final void Function(LiftTypes type, bool value)? onSelect;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
              child: Row(
                spacing: 9.w,
                children: [
                  SvgPicture.asset(type.iconPath, height: 24.h, width: 24.w),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: 24.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(type.title, style: AppTextStyles.bodyMMedium),
                          Text(
                            type.description,
                            style: AppTextStyles.bodyS
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppSwitcher(
            isActive: isActive,
            onChanged: (value) => onSelect?.call(type, value),
          ),
        ],
      );
}
