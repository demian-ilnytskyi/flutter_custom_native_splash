import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_470.dart';
import 'dep_472.dart';
import 'dep_434.dart';
import 'package:material_symbols_icons/symbols.dart';

class ForgotPasswordBody extends StatelessWidget {
  const ForgotPasswordBody({super.key, this.email});
  final String? email;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ForgetPasswordBloc, ForgetPasswordState>(
      buildWhen: (previous, current) => previous.formState != current.formState,
      builder: (context, state) {
        final followInstructions = context.l10n.passwordResetCodeSendSecond;

        return ListView(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
          physics: const ScrollPhysics(),
          children: [
            Text(
              context.l10n.forgotPassword.toUpperCase(),
              style: AppTextStyle.text24.copyWith(
                color: context.customTheme.vividBlack,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              decoration: BoxDecoration(
                color: context.customTheme.cleanWhite.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(22.r),
                border: Border.all(
                  color: context.customTheme.vividBlack.withValues(alpha: 0.12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.customTheme.blackPrimary.withValues(
                      alpha: 0.07,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                child: Column(
                  children: [
                    if (state.formState.isSended) ...[
                      const Icon(
                        Symbols.mark_email_read,
                        size: 64,
                        color: Colors.green,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        state.email.value,
                        style: AppTextStyle.text20.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.customTheme.vividBlack,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        '$followInstructions '
                        '${context.l10n.passwordResetCodeSendThirty}',
                        style: AppTextStyle.text14.copyWith(
                          color: context.customTheme.textText2Inverse,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24.h),
                      const PwResetEmailResendWidget(),
                    ] else ...[
                      FormTextFieldWidget(
                        fillColor: context.customTheme.cleanWhite,
                        initialValue: () => email ?? '',
                        readOnly: state.formState.isSending,
                        error: (context) => state.email.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        onChanged: (String value) =>
                            context.read<ForgetPasswordBloc>().add(
                                  ForgetPasswordEvent.emailUpdated(value),
                                ),
                        hintText: context.l10n.email,
                        keyboardType: TextInputType.emailAddress,
                        title: context.l10n.email,
                        borderColor: context.customTheme.vividBlack
                            .withValues(alpha: 0.08),
                        prefixIcon: Icon(
                          Symbols.email,
                          size: 20.sp,
                          color: context.customTheme.primary500,
                        ),
                      ),
                      SizedBox(height: 18.h),
                      AppButton(
                        text: context.l10n.send,
                        onPressed: state.formState.isSending
                            ? null
                            : () => context.read<ForgetPasswordBloc>().add(
                                  const ForgetPasswordEvent.sendResetCode(),
                                ),
                        isLoading: state.formState.isSending,
                        background: context.customTheme.vividBlack,
                        textStyle: AppTextStyle.text16.copyWith(
                          color: context.customTheme.accentWhite,
                          fontWeight: FontWeight.w700,
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            SendingTextWidget(
              failure: state.failure,
              sendingText: context.l10n.passwordResetCodeSending,
              successText: null,
              showSendingText: state.formState.isSending,
            ),
            SafeArea(child: SizedBox(height: 12.h)),
          ],
        );
      },
    );
  }
}
