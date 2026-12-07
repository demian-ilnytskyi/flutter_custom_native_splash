import 'package:easy_localization/easy_localization.dart';

enum LiftTypes {
  surface,
  chair,
  cabin;

  String get title => 'lift_types.$name.name'.tr();
  String get description => 'lift_types.$name.description'.tr();

  String get iconPath => switch (this) {
        surface => 'assets/a1_default_1.svg',
        chair => 'assets/a1_default_2.svg',
        cabin => 'assets/a1_default_3.svg',
      };
}
