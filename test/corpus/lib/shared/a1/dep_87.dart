import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_88.dart';
import 'dep_25.dart';
import 'dep_86.dart';

class SkillLevelTile extends StatelessWidget {
  const SkillLevelTile(
      {required this.level, required this.isActive, this.onSelect, super.key});
  final SkillLevel level;
  final bool isActive;
  final void Function(SkillLevel level, bool value)? onSelect;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 4.w),
            child: SlopeNameWidget(level: level),
          ),
          AppSwitcher(
            isActive: isActive,
            onChanged: (value) => onSelect?.call(level, value),
          ),
        ],
      );
}
