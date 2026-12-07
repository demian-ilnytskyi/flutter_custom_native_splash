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

class ForgotPasswordEmailForm extends StatelessWidget {
  const ForgotPasswordEmailForm({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        buildWhen: (previous, current) =>
            previous.formState != current.formState ||
            previous.failure != current.failure,
        builder: (context, state) => Column(
          children: [
            GeneralTextField(
              onChanged: (email) =>
                  context.read<ForgotPasswordCubit>().emailUpdated(email),
              hintText: 'Amber haven p'.tr(),
              errorText: state.email.error.value,
              showError: state.formState.isInvalid,
              initialValue: state.email.value,
              readOnly: state.formState.isLoading,
            ),
            SizedBox(height: 24.h),
            PrimaryButton(
              onTap: state.formState.isLoading
                  ? null
                  : () => context.read<ForgotPasswordCubit>().submitEmail(),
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
            SizedBox(height: 16.h),
            RecaptchaV3(
              validAction: () =>
                  context.read<ForgotPasswordCubit>().submitEmail(),
              listener: (refreshToken) =>
                  BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
                listenWhen: (previous, current) =>
                    previous.formState != current.formState,
                listener: (ctx, state) async {
                  if (state.formState == ForgotPasswordEnum.valid) {
                    refreshToken();
                  }
                },
              ),
              action: 'North umber ech',
            ),
          ],
        ),
      );
}
