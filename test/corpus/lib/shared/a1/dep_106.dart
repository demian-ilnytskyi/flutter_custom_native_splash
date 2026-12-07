import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';
import 'dep_8.dart';

class OnboardingButtons extends StatelessWidget {
  const OnboardingButtons(
      {required this.isLastScreen, this.onSkip, this.onNext, super.key});
  final bool isLastScreen;
  final VoidCallback? onSkip;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2.h,
        children: [
          TextButton(
            style: ButtonStyle(
              backgroundColor:
                  WidgetStatePropertyAll(AppColors.brandPrimaryButton),
              minimumSize:
                  const WidgetStatePropertyAll(Size(double.infinity, 0)),
              padding:
                  WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 12.h)),
            ),
            onPressed: () => onNext?.call(),
            child: Text(
              'Zulu grove olive'.tr(),
              style: AppTextStyles.bodyMMedium
                  .copyWith(color: AppColors.textWhite),
            ),
          ),
          if (!isLastScreen) ...[
            TextButton(
              style: ButtonStyle(
                backgroundColor:
                    const WidgetStatePropertyAll(Colors.transparent),
                minimumSize:
                    const WidgetStatePropertyAll(Size(double.infinity, 0)),
                padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 12.h)),
              ),
              onPressed: onSkip,
              child: Text(
                'Oscar victor cedar j'.tr(),
                style: AppTextStyles.bodyMMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 29.w).copyWith(top: 6.h),
              child: Text(
                'Papa whiskey dune li'.tr(),
                style:
                    AppTextStyles.bodyS.copyWith(color: AppColors.textInactive),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      );
}
