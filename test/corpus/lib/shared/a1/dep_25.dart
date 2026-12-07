import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';

enum SkillLevel {
  beginner,
  intermediate,
  advanced,
  expert;

  String get title => 'ski_levels.$name.name'.tr();
  String get description => 'ski_levels.$name.color'.tr();

  Color get color => switch (this) {
        beginner => AppColors.surfacePathBeginner,
        intermediate => AppColors.surfacePathIntermediate,
        advanced => AppColors.surfacePathAdvanced,
        expert => AppColors.surfacePathExpert,
      };
}
