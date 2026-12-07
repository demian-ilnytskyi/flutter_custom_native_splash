import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_481.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class LoginBody extends StatelessWidget {
  const LoginBody({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthenticationServiceHelperWidget(
      waitText: context.l10n.loggingInWait,
      builder: ({required loading}) => BlocBuilder<SignInBloc, SignInState>(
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
                    context.l10n.login.toUpperCase(),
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
              DecoratedBox(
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
                            context.read<SignInBloc>().add(
                                  SignInEvent.emailUpdated(value),
                                ),
                        error: (context) => state.email.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        keyboardType: TextInputType.emailAddress,
                        hintText: context.l10n.email,
                        title: context.l10n.email,
                        readOnly: loading || state.formState.processing,
                        borderColor: context.customTheme.vividBlack
                            .withValues(alpha: 0.08),
                        focusBorderColor: context.customTheme.vividSkyBlue,
                        prefixIcon: Icon(
                          Symbols.email,
                          size: 20.sp,
                          color: context.customTheme.primary500,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      PasswordField(
                        onChanged: (String value) =>
                            context.read<SignInBloc>().add(
                                  SignInEvent.passwordUpdated(value),
                                ),
                        readOnly: loading || state.formState.processing,
                        error: (context) => state.password.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: context.l10n.choosePassword,
                        title: context.l10n.password,
                        fillColor: context.customTheme.cleanWhite,
                        borderColor: context.customTheme.vividBlack
                            .withValues(alpha: 0.08),
                        focusBorderColor: context.customTheme.vividSkyBlue,
                        prefixIconColor: context.customTheme.primary500,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => context.goNamed(
                            KRoute.forgotPassword.name,
                            queryParameters: {
                              UrlParameters.email:
                                  context.read<SignInBloc>().state.email.value,
                            },
                          ),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: 8.h,
                              horizontal: 4.w,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: Text(
                            '${context.l10n.forgotPassword}?',
                            style: AppTextStyle.text14.copyWith(
                              color: context.customTheme.vividSkyBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      AppButton(
                        text: context.l10n.logIn,
                        onPressed: loading
                            ? null
                            : () => context.read<SignInBloc>().add(
                                  const SignInEvent.signInSubmitted(),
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
              SizedBox(height: 4.h),
              SendingTextWidget(
                failure: state.failure,
                sendingText: null,
                successText: null,
              ),
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
                child: Text.rich(
                  TextSpan(
                    text: '${context.l10n.byLoginInYouAcceptOur} ',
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
              //   isLogin: true,
              //   isLoading: loading || state.formState.processing,
              // ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.dontHaveAnAccount,
                    style: AppTextStyle.text14.copyWith(
                      color: context.customTheme.textText2Inverse,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.goNamed(KRoute.signUp.name),
                    child: Text(
                      context.l10n.signUp,
                      style: AppTextStyle.text14.copyWith(
                        color: context.customTheme.vividSkyBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
            ],
          );
        },
      ),
    );
  }
}
