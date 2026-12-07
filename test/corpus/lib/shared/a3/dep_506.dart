import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_504.dart';
import 'dep_505.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordBody extends StatelessWidget {
  const ResetPasswordBody({super.key, this.code});
  final String? code;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckVerificationCodeCubit, bool?>(
      builder: (context, codeIsValid) {
        // ⏳ Loading / initial state
        if (codeIsValid == null) {
          return const Center(child: CircularProgressIndicator());
        }

        // ❌ Wrong code UI
        // ❌ Wrong code UI
        if (codeIsValid == false) {
          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            physics: const ScrollPhysics(),
            children: [
              Text(
                context.l10n.resetPasswordTitle.toUpperCase(),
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
                    color:
                        context.customTheme.vividBlack.withValues(alpha: 0.12),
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
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                child: Column(
                  children: [
                    const PageStepWidget(currentPageIndex: 2, length: 3),
                    SizedBox(height: 16.h),
                    Icon(
                      Icons.error_outline,
                      size: 64.sp,
                      color: context.customTheme.semanticError300,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      context.l10n.invalidOrExpiredCode,
                      style: AppTextStyle.text18.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.customTheme.vividBlack,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      context.l10n.pleaseTryAgain,
                      style: AppTextStyle.text14.copyWith(
                        color: context.customTheme.textText2Inverse,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),
                    AppButton(
                      text: context.l10n.backToSignIn,
                      onPressed: () => context.goNamed(KRoute.signIn.name),
                      background: context.customTheme.vividBlack,
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        // ✅ Reset Form
        return BlocConsumer<PasswordResetBloc, PasswordResetState>(
          buildWhen: (previous, current) =>
              previous.formState != current.formState,
          listenWhen: (previous, current) =>
              previous.formState != current.formState,
          listener: (context, state) {
            if (state.formState == PasswordResetEnum.success) {
              context.dialog.agreeDialog(
                onClose: () {
                  context.goNamed(
                    KRoute.signIn.name,
                  );
                },
                title: context.l10n.passwordChanged,
                description: context.l10n.resetPasswordDialogDescription,
                confirmButtonText: context.l10n.continueButtonText,
                cancelButtonText: null,
              );
            }
          },
          builder: (context, state) {
            return ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              physics: const ScrollPhysics(),
              children: [
                Text(
                  context.l10n.resetPasswordTitle.toUpperCase(),
                  style: AppTextStyle.text24.copyWith(
                    color: context.customTheme.vividBlack,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  decoration: BoxDecoration(
                    color:
                        context.customTheme.cleanWhite.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(22.r),
                    border: Border.all(
                      color: context.customTheme.vividBlack
                          .withValues(alpha: 0.12),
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
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: Column(
                    children: [
                      const PageStepWidget(
                        currentPageIndex: 2,
                        length: 3,
                      ),
                      SizedBox(height: 16.h),
                      PasswordField(
                        onChanged: (String value) =>
                            context.read<PasswordResetBloc>().add(
                                  PasswordResetEvent.passwordUpdated(
                                    value,
                                  ),
                                ),
                        hintText: context.l10n.choosePassword,
                        error: (context) => state.password.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        title: context.l10n.password,
                        fillColor: context.customTheme.cleanWhite,
                      ),
                      SizedBox(height: 16.h),
                      PasswordField(
                        onChanged: (String value) =>
                            context.read<PasswordResetBloc>().add(
                                  PasswordResetEvent.confirmPasswordUpdated(
                                    value,
                                  ),
                                ),
                        hintText: context.l10n.reTypeChosenPassword,
                        error: (context) {
                          if (state.password.value !=
                              state.confirmPassword.value) {
                            return context.l10n.confirmPasswordInvalid;
                          }
                          return state.confirmPassword.error.value(context);
                        },
                        showErrorText: state.formState.isInvalid,
                        title: context.l10n.confirmPassword,
                        fillColor: context.customTheme.cleanWhite,
                      ),
                      SizedBox(height: 24.h),
                      AppButton(
                        text: context.l10n.changePassword,
                        onPressed: state.formState == PasswordResetEnum.sending
                            ? null
                            : () => context.read<PasswordResetBloc>().add(
                                  PasswordResetEvent.passwordReset(code),
                                ),
                        isLoading: state.formState == PasswordResetEnum.sending,
                        background: context.customTheme.vividBlack,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                SendingTextWidget(
                  failure: state.failure,
                  sendingText: context.l10n.passwordResetCodeSending,
                  successText: null,
                  showSendingText: state.formState == PasswordResetEnum.sending,
                ),
                SafeArea(child: SizedBox(height: 12.h)),
              ],
            );
          },
        );
      },
    );
  }
}
