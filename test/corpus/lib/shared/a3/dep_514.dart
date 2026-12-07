import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_513.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class SignUpBody extends StatelessWidget {
  const SignUpBody({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthenticationServiceHelperWidget(
      waitText: context.l10n.loading,
      builder: ({required loading}) => BlocBuilder<SignUpBloc, SignUpState>(
        buildWhen: (previous, current) =>
            previous.formState != current.formState,
        builder: (context, state) {
          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            physics: const ScrollPhysics(),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.signUp.toUpperCase(),
                    style: AppTextStyle.text24.copyWith(
                      color: context.customTheme.vividBlack,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                    ),
                  ),
                  const SettingsButtonWidget(),
                ],
              ),
              SizedBox(height: 24.h),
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
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: Column(
                    children: [
                      TextFieldWidget(
                        fillColor: context.customTheme.cleanWhite,
                        onChanged: (String value) =>
                            context.read<SignUpBloc>().add(
                                  SignUpEvent.emailUpdated(value),
                                ),
                        hintText: context.l10n.email,
                        readOnly: loading || state.formState.processing,
                        title: context.l10n.email,
                        error: (context) => state.email.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        keyboardType: TextInputType.emailAddress,
                        borderColor: context.customTheme.vividBlack
                            .withValues(alpha: 0.08),
                        focusBorderColor: context.customTheme.vividSkyBlue,
                        prefixIcon: Icon(
                          Symbols.email,
                          size: 20.sp,
                          color: context.customTheme.primary500,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      PasswordField(
                        onChanged: (String value) =>
                            context.read<SignUpBloc>().add(
                                  SignUpEvent.passwordUpdated(value),
                                ),
                        hintText: context.l10n.choosePassword,
                        readOnly: loading || state.formState.processing,
                        error: (context) => state.password.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        title: context.l10n.password,
                        fillColor: context.customTheme.cleanWhite,
                        borderColor: context.customTheme.vividBlack
                            .withValues(alpha: 0.08),
                        focusBorderColor: context.customTheme.vividSkyBlue,
                        prefixIconColor: context.customTheme.primary500,
                      ),
                      SizedBox(height: 6.h),
                      PasswordField(
                        onChanged: (String value) =>
                            context.read<SignUpBloc>().add(
                                  SignUpEvent.confirmPasswordUpdated(value),
                                ),
                        hintText: context.l10n.reTypeChosenPassword,
                        error: (context) =>
                            state.password.value != state.confirmPassword.value
                                ? context.l10n.confirmPasswordInvalid
                                : null,
                        showErrorText: state.formState.isInvalid,
                        readOnly: loading || state.formState.processing,
                        title: context.l10n.confirmPassword,
                        fillColor: context.customTheme.cleanWhite,
                        borderColor: context.customTheme.vividBlack
                            .withValues(alpha: 0.08),
                        focusBorderColor: context.customTheme.vividSkyBlue,
                        prefixIconColor: context.customTheme.primary500,
                      ),
                      SizedBox(height: 10.h),
                      AppButton(
                        text: context.l10n.signUp,
                        onPressed: loading
                            ? null
                            : () => context.read<SignUpBloc>().add(
                                  const SignUpEvent.signUpSubmitted(),
                                ),
                        isLoading: state.formState.processing,
                        background: context.customTheme.vividBlack,
                        textStyle: AppTextStyle.text16.copyWith(
                          color: context.customTheme.accentWhite,
                          fontWeight: FontWeight.w700,
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              SendingTextWidget(
                failure: state.failure,
                sendingText: null,
                successText: null,
              ),
              SizedBox(height: 4.h),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
                child: Text.rich(
                  TextSpan(
                    text: '${context.l10n.bySigningUpYouAcceptOur} ',
                    style: AppTextStyle.text12.copyWith(
                      color: context.customTheme.textText3Inverse,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(
                        text: context.l10n.termsOfService,
                        style: AppTextStyle.text12.copyWith(
                          color: context.customTheme.vividSkyBlue,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                        mouseCursor: SystemMouseCursors.click,
                        recognizer: TapGestureRecognizer()
                          ..onTap = () =>
                              context.read<UrlCubit>().launchTermsOfService(),
                      ),
                      TextSpan(
                        text: ' ${context.l10n.and} ',
                        style: AppTextStyle.text12.copyWith(
                          color: context.customTheme.textText3Inverse,
                          height: 1.5,
                        ),
                      ),
                      TextSpan(
                        text: context.l10n.privacyPolicy,
                        style: AppTextStyle.text12.copyWith(
                          color: context.customTheme.vividSkyBlue,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                        mouseCursor: SystemMouseCursors.click,
                        recognizer: TapGestureRecognizer()
                          ..onTap = () =>
                              context.read<UrlCubit>().launchPrivacyPolicy(),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  softWrap: true,
                ),
              ),

              // Padding(
              //   padding: EdgeInsets.symmetric(vertical: 24.h),
              //   child: Row(
              //     children: [
              //       Expanded(
              //         child: Divider(
              //           color: context.customTheme.accentOpacityColors8,
              //         ),
              //       ),
              //       Padding(
              //         padding: EdgeInsets.symmetric(horizontal: 16.w),
              //         child: Text(
              //           context.l10n.or,
              //           style: AppTextStyle.text12.copyWith(
              //             color: context.customTheme.textText3Inverse,
              //             fontWeight: FontWeight.w600,
              //           ),
              //         ),
              //       ),
              //       Expanded(
              //         child: Divider(
              //           color: context.customTheme.accentOpacityColors8,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              // SocialAuthButtons(
              //   isLogin: false,
              //   isLoading: loading || state.formState.processing,
              // ),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.alreadyHaveAnAccount,
                    style: AppTextStyle.text14.copyWith(
                      color: context.customTheme.textText2Inverse,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.goNamed(KRoute.signIn.name),
                    child: Text(
                      context.l10n.login,
                      style: AppTextStyle.text14.copyWith(
                        color: context.customTheme.vividSkyBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
            ],
          );
        },
      ),
    );
  }
}
