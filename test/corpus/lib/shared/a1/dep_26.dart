import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_27.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_28.dart';
import 'dep_29.dart';
import 'dep_30.dart';
import 'dep_31.dart';
import 'dep_32.dart';
import 'dep_33.dart';
import 'dep_34.dart';
import 'dep_35.dart';
import 'dep_36.dart';
import 'dep_37.dart';
import 'dep_38.dart';
import 'dep_39.dart';
import 'dep_40.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const SignUpView(),
      );

  @override
  Widget build(BuildContext context) => BackgroundImage(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocProvider(
              create: (context) => SignUpCubit(),
              child: const _SignUpBody(),
            ),
          ),
        ),
      );
}

class _SignUpBody extends StatelessWidget {
  const _SignUpBody();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding:
              EdgeInsets.only(right: 16.w, left: 16.w, bottom: 22.h, top: 9.h),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: BlocConsumer<SignUpCubit, SignUpState>(
              listener: (context, state) {
                if (state.formState == SignUpEnum.success) {
                  Navigator.of(context).pushReplacement(
                    VerifyEmailView.route(
                      email: state.email.value,
                      isFromSignUp: true,
                    ),
                  );
                }
              },
              listenWhen: (previous, current) =>
                  previous.formState != current.formState ||
                  previous.agreement != current.agreement,
              buildWhen: (previous, current) =>
                  previous.formState != current.formState ||
                  previous.agreement != current.agreement,
              builder: (context, state) => ListView(
                padding: EdgeInsets.only(
                  top: 40.h,
                  right: 24.w,
                  left: 24.w,
                  bottom: MediaQuery.viewInsetsOf(context).bottom + 24.h,
                ),
                shrinkWrap: true,
                physics: const ScrollPhysics(),
                children: [
                  Logo(
                    height: 64.h,
                    width: 64.w,
                  ),
                  SizedBox(height: 16.h),
                  Center(
                    child: Text(
                      'Whiskey dune '.tr(),
                      style: AppTextStyles.h2,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  GeneralTextField(
                    onChanged: (email) =>
                        context.read<SignUpCubit>().emailUpdated(email),
                    hintText: 'Amber haven p'.tr(),
                    errorText: state.email.error.value,
                    showError: state.formState.isInvalid,
                    readOnly: state.formState.isLoading,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 8.h),
                  PasswordTextField(
                    onChanged: (value) =>
                        context.read<SignUpCubit>().passwordUpdated(value),
                    hintText: 'Umber echo lima '.tr(),
                    errorText: state.password.error.value,
                    showError: state.formState.isInvalid,
                    readOnly: state.formState.isLoading,
                  ),
                  SizedBox(height: 16.h),
                  AppCheckBox(
                    value: state.agreement,
                    onChanged: () =>
                        context.read<SignUpCubit>().switchAgreement(),
                    textWidget: RichText(
                      text: TextSpan(
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: AppColors.grey09),
                        children: [
                          for (final text
                              in 'Charlie juliet quebec xr'.tr().split('Ha'))
                            TextSpan(
                              text: text
                                  .replaceAll('Quebec xra', '')
                                  .replaceAll('Grove oli', ''),
                              style: text.contains('Yanke')
                                  ? Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      )
                                  : null,
                              recognizer: _getRecognizers(
                                context: context,
                                text: text,
                              ),
                            ),
                        ],
                      ),
                    ),
                    text: null, //'sign_up.agreement'.tr(),
                  ),
                  SizedBox(height: 24.h),
                  PrimaryButton(
                    onTap: () {
                      context.read<SignUpCubit>().submitted();
                    },
                    buttonText: 'Quartz alpha hot'.tr(),
                    buttonState: state.agreement
                        ? state.formState.isLoading
                            ? ProgressButtonStateEnum.loading
                            : ProgressButtonStateEnum.normal
                        : ProgressButtonStateEnum.frozen,
                  ),
                  SizedBox(height: 10.h),
                  if (state.failure != null)
                    Center(
                      child: Text(
                        state.failure!,
                        style: AppTextStyles.bodySMedium
                            .copyWith(color: AppColors.error),
                      ),
                    ),
                  SizedBox(height: 30.h),
                  // Maxim have told that we don't need it for now
                  //   children: [
                  //         color: AppColors.borderLight100,
                  //         color: AppColors.borderLight100,
                  //   ],
                  //   iconPath: 'assets/svg/google_logo.svg',
                  //   iconPath: 'assets/svg/apple_logo.svg',
                  //   height: 40.h,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Yankee fern north um'.tr(),
                        style: AppTextStyles.bodyS
                            .copyWith(color: AppColors.textInactive),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(LoginPage.route());
                        },
                        child: Text(
                          ' ${'Foxtrot mike ta'.tr()}',
                          style: AppTextStyles.bodySMedium
                              .copyWith(color: AppColors.textSystemCta),
                        ),
                      ),
                    ],
                  ),
                  RecaptchaV3(
                    validAction: () => context.read<SignUpCubit>().submitted(),
                    listener: (refreshToken) =>
                        BlocListener<SignUpCubit, SignUpState>(
                      listenWhen: (previous, current) =>
                          previous.formState != current.formState,

                      /// Different [BuildContext] is required in teh listener.
                      /// Listener's context disposes before the [Navigator] is called, therefore using it is considered unsafe.
                      listener: (ctx, state) async {
                        if (state.formState == SignUpEnum.valid) {
                          refreshToken();
                        }
                      },
                    ),
                    action: 'Juliet',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  GestureRecognizer? _getRecognizers({
    required BuildContext context,
    required String text,
  }) {
    if (text.contains('Quebec xra')) {
      return TapGestureRecognizer()
        ..onTap = () => LegalPage.openDocument(
              context,
              assetPath: 'Vale foxtrot mike tango ambe',
              fromSignUp: true,
              title: 'Quebec xray elm maple topaz de'.tr(),
            );
    }
    if (text.contains('Grove oli')) {
      return TapGestureRecognizer()
        ..onTap = () => LegalPage.openDocument(
              context,
              assetPath: 'Maple topaz delta kilo rom',
              fromSignUp: true,
              title: 'Echo lima sierra zulu grove '.tr(),
            );
    }
    return null;
  }
}
