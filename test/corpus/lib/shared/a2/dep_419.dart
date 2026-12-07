import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_418.dart';
import 'dep_322.dart';

class LoginEmailBody extends StatelessWidget {
  const LoginEmailBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: BlocBuilder<SignInBloc, SignInState>(
            buildWhen: (previous, current) =>
                previous.formState != current.formState,
            builder: (context, state) {
              return SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      SizedBox(height: 64.h),
                      AppText(
                        context.l10n.enterYourLogInInfo,
                        style: TextStyles.font20w700Height14Spacing03WLivvic,
                        textColor: appColorBlack,
                        textAlign: TextAlign.center,
                      ),
                      AppText(
                        context.l10n.welcomeBackExclamation,
                        style: TextStyles.font12w400Italic.copyWith(
                          letterSpacing: -0.3.w,
                          height: 1.9,
                        ),
                        textColor: newdarkgreen,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 60.h),
                      TextFieldWidget(
                        onChanged: (String value) => context
                            .read<SignInBloc>()
                            .add(SignInEvent.emailUpdated(value)),
                        readOnly: state.formState.processing,
                        error: (context) => state.email.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        keyboardType: TextInputType.emailAddress,
                        hintText: context.l10n.emailExampleHint,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(
                            left: 12.w,
                            right: 8.w,
                            top: 10.h,
                            bottom: 10.h,
                          ),
                          child: SvgImageWidget(
                            'assets/a2_forgot_password_screen_87.svg', // Path to your SVG file
                            size: 24.sp,
                            color: authEmailHintColor,
                            fit: BoxFit.none,
                          ),
                        ),
                        suffixIconConstraints: BoxConstraints(maxWidth: 40.w),
                        prefixIconConstraints: BoxConstraints(maxWidth: 40.w),
                        autofillHints: const [AutofillHints.email],
                        borderColor: authEmailHintColor,
                        borderWidth: 1,
                      ),
                      SizedBox(height: 16.h),
                      PasswordField(
                        onChanged: (String value) => context
                            .read<SignInBloc>()
                            .add(SignInEvent.passwordUpdated(value)),
                        hintText: context.l10n.passwordLow,
                        readOnly: state.formState.processing,
                        error: (context) => state.password.error.value(context),
                        showErrorText: state.formState.isInvalid,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => context.pushNamed(
                            AppRoutes.forgotPassword.name,
                            queryParameters: {
                              UrlParameters.email: context
                                  .read<SignInBloc>()
                                  .state
                                  .email
                                  .value,
                            },
                          ),
                          style: ButtonStyle(
                            padding: WidgetStatePropertyAll(
                              EdgeInsets.symmetric(
                                vertical: 8.h,
                              ).copyWith(right: 8.w),
                            ),
                            shape: const WidgetStatePropertyAll(
                              RoundedRectangleBorder(),
                            ),
                          ),
                          child: Text(
                            context.l10n.forgotPasswordQuestion,
                            style: TextStyles.font14w700.copyWith(
                              color: newcol,
                              letterSpacing: -0.3.w,
                              height: 1.9,
                            ),
                          ),
                        ),
                      ),
                      SendingTextWidget(
                        failure: state.failure,
                        sendingText: context.l10n.loggingInWait,
                        successText: null,
                        showSendingText: state.formState.processing,
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(height: 8.h),
                        AppButton(
                          onPressed: () => context.read<SignInBloc>().add(
                            const SignInEvent.signInSubmitted(),
                          ),
                          text: context.l10n.continueButton,
                          isLoading: state.formState.processing,
                          background: newappcolor,
                          textStyle: TextStyles.font20w600Height125Spacing038
                              .copyWith(color: newappColorWhite),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                        ),
                        SafeArea(child: SizedBox(height: 16.h)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
