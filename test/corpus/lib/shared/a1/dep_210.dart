import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class CustomDialogContainer extends StatelessWidget {
  const CustomDialogContainer({
    super.key,
    required this.iconName,
    required this.title,
    required this.descirption,
    required this.cancelButtonText,
    required this.continueButtonText,
    required this.onContinue,
    this.confirmButton,
    this.textPrimaryColor,
    this.buttonPrimaryColor,
    this.centerWidget,
    this.buttonIsLoading = false,
    this.onCancel,
    this.isCancelLoading = false,
    this.showCloseButton = true,
    this.physics,
    this.primary,
  });
  final String iconName;
  final String title;
  final String descirption;
  final String cancelButtonText;
  final String continueButtonText;
  final void Function()? onContinue;
  final Widget? confirmButton;
  final Widget? centerWidget;
  final Color? textPrimaryColor;
  final Color? buttonPrimaryColor;
  final bool buttonIsLoading;
  final Future<void> Function()? onCancel;
  final bool isCancelLoading;
  final bool showCloseButton;
  final ScrollPhysics? physics;
  final bool? primary;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: AppColors.surfaceGeneralWhite,
        ),
        child: ListView(
          padding:
              EdgeInsetsGeometry.symmetric(horizontal: 16.w, vertical: 24.h),
          shrinkWrap: true,
          primary: primary ?? true,
          physics: physics ?? const ScrollPhysics(),
          children: [
            SvgPicture.asset(
              'assets/svg/$iconName.svg',
              width: 44.w,
              height: 44.h,
              colorFilter: ColorFilter.mode(
                  textPrimaryColor ?? AppColors.stateDestructiveAccent,
                  BlendMode.srcIn),
            ),
            SizedBox(
              height: 8.h,
            ),
            Text(
              title,
              style: AppTextStyles.bodyLMedium.copyWith(
                color: textPrimaryColor ?? AppColors.stateDestructiveAccent,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              descirption,
              style: AppTextStyles.bodySMedium.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: 16.h,
            ),
            if (centerWidget != null) centerWidget!,
            Row(
              spacing: 8.w,
              children: [
                if (showCloseButton)
                  Expanded(
                    child: PrimaryButton(
                      onTap: () async {
                        final dialogCubit = context.read<DialogCubit>();
                        await onCancel?.call();
                        dialogCubit.closeDialog();
                      },
                      buttonState: isCancelLoading
                          ? ProgressButtonStateEnum.loading
                          : buttonIsLoading
                              ? ProgressButtonStateEnum.frozen
                              : ProgressButtonStateEnum.normal,
                      buttonText: cancelButtonText,
                      backgroundColor: Colors.transparent,
                      border: BorderSide(
                          color: AppColors.brandSecondaryButton, width: 2.w),
                      textColor: AppColors.brandSecondaryButton,
                    ),
                  ),
                Expanded(
                  child: confirmButton ??
                      PrimaryButton(
                        onTap: onContinue,
                        buttonText: continueButtonText,
                        buttonState: buttonIsLoading
                            ? ProgressButtonStateEnum.loading
                            : isCancelLoading
                                ? ProgressButtonStateEnum.frozen
                                : ProgressButtonStateEnum.normal,
                        backgroundColor: buttonPrimaryColor ??
                            AppColors.stateDestructiveAccent,
                      ),
                ),
              ],
            ),
          ],
        ),
      );
}
