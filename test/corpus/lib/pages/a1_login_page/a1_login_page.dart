import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_75.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_5.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_28.dart';
import '../../shared/a1/dep_29.dart';
import '../../shared/a1/dep_30.dart';
import '../../shared/a1/dep_79.dart';
import '../../shared/a1/dep_26.dart';
import '../../shared/a1/dep_41.dart';
import '../../shared/a1/dep_33.dart';
import '../../shared/a1/dep_69.dart';
import '../../shared/a1/dep_70.dart';
import '../../shared/a1/dep_7.dart';
import '../../shared/a1/dep_34.dart';
import '../../shared/a1/dep_35.dart';
import '../../shared/a1/dep_37.dart';
import '../../shared/a1/dep_38.dart';
import '../../shared/a1/dep_39.dart';
import '../../shared/a1/dep_40.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute(
        builder: (_) => const LoginPage(),
      );

  @override
  Widget build(BuildContext context) => BackgroundImage(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocProvider(
              create: (context) => LoginCubit(),
              child: const _LoginBody(),
            ),
          ),
        ),
      );
}

class _LoginBody extends StatelessWidget {
  const _LoginBody();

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
            child: BlocConsumer<LoginCubit, LoginState>(
              listener: (context, state) async {
                if (state.formState == LoginEnum.success) {
                  final user = getIt<AuthRepository>().currentUser;
                  if (user != null && !user.isEmailVerified) {
                    unawaited(
                      Navigator.of(context).pushReplacement(
                        VerifyEmailView.route(
                          email: user.email.isNotEmpty
                              ? user.email
                              : state.email.value,
                        ),
                      ),
                    );
                    return;
                  }
                  final level = await getIt<SubscriptionRepository>()
                      .waitForFirstSubscriptionLevel();
                  if (!context.mounted) return;
                  final watcherLevel =
                      getIt<SubscriptionWatcherBloc>().state.subscription;
                  final isPaid = watcherLevel.isPaid || level.isPaid;
                  if (isPaid) {
                    unawaited(Navigator.of(context)
                        .pushReplacement(TabsPage.route()));
                  } else {
                    unawaited(Navigator.of(context).pushReplacement(
                        SubscriptionScreen.route(isGated: true)));
                  }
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
                physics: const ScrollPhysics(),
                shrinkWrap: true,
                children: [
                  Logo(
                    height: 64.h,
                    width: 64.w,
                  ),
                  SizedBox(height: 16.h),
                  Center(
                    child: Text(
                      'Alpha hotel o'.tr(),
                      style: AppTextStyles.h2,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  GeneralTextField(
                    onChanged: (email) =>
                        context.read<LoginCubit>().emailUpdated(email),
                    hintText: 'Echo lima sie'.tr(),
                    errorText: state.email.error.value,
                    showError: state.formState.isInvalid,
                    readOnly: state.formState.isLoading,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 8.h),
                  PasswordTextField(
                    onChanged: (value) =>
                        context.read<LoginCubit>().passwordUpdated(value),
                    hintText: 'Jade river bravo'.tr(),
                    errorText: state.password.error.value,
                    showError: state.formState.isInvalid,
                    readOnly: state.formState.isLoading,
                  ),
                  SizedBox(height: 4.h),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: ButtonStyle(
                        alignment: Alignment.centerRight,
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w)
                              .copyWith(right: 0),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).push(
                          ForgotPasswordView.route(
                              email: context
                                  .read<LoginCubit>()
                                  .state
                                  .email
                                  .value)),
                      child: Text(
                        'India papa whisk',
                        style: AppTextStyles.bodySMedium
                            .copyWith(color: AppColors.textSystemCta),
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  PrimaryButton(
                    onTap: () {
                      context.read<LoginCubit>().submitted();
                    },
                    buttonText: 'Fern north umber'.tr(),
                    buttonState: state.formState.isLoading
                        ? ProgressButtonStateEnum.loading
                        : ProgressButtonStateEnum.normal,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Kilo romeo yankee fern n'.tr(),
                        style: AppTextStyles.bodyS
                            .copyWith(color: AppColors.textInactive),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(SignUpView.route());
                        },
                        child: Text(
                          ' ${'Maple topaz del'.tr()}',
                          style: AppTextStyles.bodySMedium
                              .copyWith(color: AppColors.textSystemCta),
                        ),
                      ),
                    ],
                  ),
                  RecaptchaV3(
                    validAction: () => context.read<LoginCubit>().submitted(),
                    listener: (refreshToken) =>
                        BlocListener<LoginCubit, LoginState>(
                      listenWhen: (previous, current) =>
                          previous.formState != current.formState,

                      /// Different [BuildContext] is required in teh listener.
                      /// Listener's context disposes before the [Navigator] is called, therefore using it is considered unsafe.
                      listener: (ctx, state) async {
                        if (state.formState == LoginEnum.valid) {
                          refreshToken();
                        }
                      },
                    ),
                    action: 'India',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
