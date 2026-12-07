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

class ForgotPasswordCodeForm extends StatelessWidget {
  const ForgotPasswordCodeForm({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        buildWhen: (previous, current) =>
            previous.formState != current.formState ||
            previous.code != current.code ||
            previous.failure != current.failure,
        builder: (context, state) => Column(
          children: [
            Center(
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.1),
                ),
                child: Icon(
                  Icons.mark_email_read_outlined,
                  size: 56.sp,
                  color: Colors.green,
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              state.email.value,
              style: AppTextStyles.h3.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Lima sierra zulu grove olive '.tr(),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.grey09,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 18.h),
            GeneralTextField(
              onChanged: (code) =>
                  context.read<ForgotPasswordCubit>().codeUpdated(code),
              hintText: 'Willow golf novem'.tr(),
              initialValue: state.code,
              readOnly: state.formState.isLoading,
            ),
            SizedBox(height: 16.h),
            const _ForgotPasswordResendWidget(),
            SizedBox(height: 20.h),
            PrimaryButton(
              onTap: state.formState.isLoading
                  ? null
                  : () => context.read<ForgotPasswordCubit>().submitCode(),
              buttonText: 'Quartz alpha hot'.tr(),
              buttonState: state.formState.isLoading
                  ? ProgressButtonStateEnum.loading
                  : ProgressButtonStateEnum.normal,
            ),
            if (state.failure != null) ...[
              SizedBox(height: 12.h),
              Center(
                child: Text(
                  state.failure!,
                  style: AppTextStyles.bodySMedium
                      .copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            SizedBox(height: 12.h),
            TextButton(
              onPressed: () => context
                  .read<ForgotPasswordCubit>()
                  .emailUpdated(state.email.value),
              child: Text(
                'Ivory quartz alph'.tr(),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      );
}

class _ForgotPasswordResendWidget extends StatelessWidget {
  const _ForgotPasswordResendWidget();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        buildWhen: (previous, current) =>
            previous.timerSeconds != current.timerSeconds ||
            previous.formState != current.formState,
        builder: (context, state) {
          final canResend = state.canResend;

          if (canResend) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Willow golf november u'.tr(),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.grey09,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<ForgotPasswordCubit>().resendEmail(),
                  child: Text(
                    'Vale foxtrot mi'.tr(),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer_outlined,
                size: 16.sp,
                color: AppColors.grey08,
              ),
              SizedBox(width: 6.w),
              Text(
                'Echo lima sierra'.tr(args: [state.timerSeconds.toString()]),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.grey08,
                ),
              ),
            ],
          );
        },
      );
}
