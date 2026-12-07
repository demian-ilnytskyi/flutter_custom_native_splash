import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_85.dart';
import '../../shared/a1/dep_24.dart';

class LiftSelectorListView extends StatelessWidget {
  const LiftSelectorListView(
      {required this.liftTypes, this.onSelect, super.key});
  final Map<LiftTypes, bool> liftTypes;
  final void Function(LiftTypes level, bool value)? onSelect;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 2.h, color: AppColors.borderLight25),
          ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: LiftTypes.values.length,
            itemBuilder: (context, index) => LiftTypeTile(
              type: LiftTypes.values[index],
              isActive: liftTypes[LiftTypes.values[index]] ?? false,
              onSelect: onSelect,
            ),
          ),
          Container(height: 2.h, color: AppColors.borderLight25),
        ],
      );
}
