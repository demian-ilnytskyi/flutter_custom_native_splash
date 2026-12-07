import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MapOutOfAreaPopup extends StatelessWidget {
  const MapOutOfAreaPopup({
    super.key,
    required this.hidePopup,
    required this.onDismiss,
  });

  final bool hidePopup;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => SafeArea(
        child:
            BlocBuilder<FlutterMapManagementCubit, FlutterMapManagementState>(
          builder: (context, stMap) => !stMap.isUserInsideArea && !hidePopup
              ? BlocBuilder<HomeNavigationCubit, HomeNavigationEnum>(
                  builder: (context, state) {
                    if (state != HomeNavigationEnum.industry &&
                        state != HomeNavigationEnum.resort) {
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w)
                              .copyWith(bottom: 98.h),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              color: AppColors.surfaceGeneralWhite,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 24.h, horizontal: 12.w),
                              child: Column(
                                spacing: 32.w,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    FlavorConfig.outOfAreaMessage,
                                    style: AppTextStyles.bodyLMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  PrimaryButton(
                                    onTap: () {
                                      context
                                          .read<AnalyticsCubit>()
                                          .outOfResortPopupDismissed();
                                      onDismiss();
                                    },
                                    buttonText: 'Slate charlie juliet'.tr(),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 29.w, vertical: 12.h),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                )
              : const SizedBox.shrink(),
        ),
      );
}
