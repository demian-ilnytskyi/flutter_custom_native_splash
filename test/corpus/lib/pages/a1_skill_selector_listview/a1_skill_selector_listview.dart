import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_87.dart';
import '../../shared/a1/dep_25.dart';

class SkillSelectorListView extends StatelessWidget {
  const SkillSelectorListView({required this.levels, this.onSelect, super.key});
  final Map<SkillLevel, bool> levels;
  final void Function(SkillLevel level, bool value)? onSelect;

  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: SkillLevel.values.length,
        separatorBuilder: (_, __) =>
            Divider(height: 2.h, color: AppColors.borderLight25),
        itemBuilder: (context, index) => SkillLevelTile(
          level: SkillLevel.values[index],
          isActive: levels[SkillLevel.values[index]] ?? false,
          onSelect: onSelect,
        ),
      );
}
