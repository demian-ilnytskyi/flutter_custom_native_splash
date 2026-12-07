import 'package:easy_localization/easy_localization.dart';

enum OnboardingStep {
  intro(1),
  skillLevel(2),
  liftTypes(3),
  done(4);

  const OnboardingStep(this.value);
  final int value;

  static OnboardingStep fromIndex(int index) =>
      OnboardingStep.values.firstWhere(
        (step) => step.value == index,
        orElse: () => OnboardingStep.intro,
      );

  String get title => 'onboard.step_${value}_title'.tr();
  String get description => 'onboard.step_${value}_description'.tr();
}
