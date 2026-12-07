import 'dart:async';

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
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class VerifyEmailView extends StatelessWidget {
  const VerifyEmailView({
    super.key,
    this.email,
    this.isFromSignUp = false,
  });

  final String? email;
  final bool isFromSignUp;

  static MaterialPageRoute<void> route({
    String? email,
    bool isFromSignUp = false,
  }) =>
      MaterialPageRoute<void>(
        builder: (_) => VerifyEmailView(
          email: email,
          isFromSignUp: isFromSignUp,
        ),
      );

  @override
  Widget build(BuildContext context) => BackgroundImage(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocProvider(
              create: (_) => VerifyEmailCubit(sendOnStart: !isFromSignUp),
              child: _VerifyEmailBody(
                email: email,
                isFromSignUp: isFromSignUp,
              ),
            ),
          ),
        ),
      );
}

class _VerifyEmailBody extends StatelessWidget {
  const _VerifyEmailBody({
    this.email,
    required this.isFromSignUp,
  });

  final String? email;
  final bool isFromSignUp;

  void _onVerified(BuildContext context) {
    if (isFromSignUp) {
      Navigator.of(context).pushReplacement(OnboardingPage.route());
    } else {
      final isPaid =
          getIt<SubscriptionWatcherBloc>().state.subscription.isPaid;
      if (isPaid) {
        Navigator.of(context).pushReplacement(TabsPage.route());
      } else {
        Navigator.of(context).pushReplacement(
          SubscriptionScreen.route(isGated: true),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: EdgeInsets.only(right: 16.w, left: 16.w, bottom: 22.h, top: 9.h),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: BlocConsumer<VerifyEmailCubit, VerifyEmailState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status,
              listener: (context, state) {
                if (state.isSuccess) {
                  _onVerified(context);
                }
              },
              buildWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.code != current.code ||
                  previous.failure != current.failure,
              builder: (context, state) => ListView(
                padding: EdgeInsets.only(
                  top: 8.h,
                  right: 24.w,
                  left: 24.w,
                  bottom: MediaQuery.viewInsetsOf(context).bottom + 24.h,
                ),
                shrinkWrap: true,
                physics: const ScrollPhysics(),
                children: [
                  const _VerifyEmailTopBar(),
                  SizedBox(height: 16.h),
                  Center(
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.1),
                      ),
                      child: Icon(
                        Icons.mail_outline,
                        size: 56.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    'Haven pearl willow golf novembe'.tr(),
                    style: AppTextStyles.h2,
                    textAlign: TextAlign.center,
                  ),
                  if (email != null && email!.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Text(
                      email!,
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: 8.h),
                  Text(
                    'Victor cedar jade river bravo india p'.tr(),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.grey09,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  GeneralTextField(
                    onChanged: (code) =>
                        context.read<VerifyEmailCubit>().codeUpdated(code),
                    hintText: 'Willow golf novem'.tr(),
                    initialValue: state.code,
                    readOnly: state.status.isLoading,
                  ),
                  SizedBox(height: 16.h),
                  const _VerifyEmailResendWidget(),
                  SizedBox(height: 20.h),
                  PrimaryButton(
                    onTap: state.status.isLoading
                        ? null
                        : () => context
                            .read<VerifyEmailCubit>()
                            .submitVerification(),
                    buttonText: 'Birch ivory quartz '.tr(),
                    buttonState: state.status.isLoading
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
                  const _VerifyEmailLogoutButton(),
                ],
              ),
            ),
          ),
        ),
      );
}

class _VerifyEmailTopBar extends StatelessWidget {
  const _VerifyEmailTopBar();

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: 24.h),
        child: Center(
          child: Logo(height: 64.h, width: 64.w),
        ),
      );
}

class _VerifyEmailLogoutButton extends StatelessWidget {
  const _VerifyEmailLogoutButton();

  Future<void> _handleLogout(BuildContext context) async {
    await getIt<AuthRepository>().logout();
    if (context.mounted) {
      await Navigator.of(context).pushAndRemoveUntil(
        LoginPage.route(),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: () => unawaited(_handleLogout(context)),
        child: Text(
          'Topaz delta kilo ro'.tr(),
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.grey09,
          ),
        ),
      );
}

class _VerifyEmailResendWidget extends StatelessWidget {
  const _VerifyEmailResendWidget();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VerifyEmailCubit, VerifyEmailState>(
        buildWhen: (previous, current) =>
            previous.timerSeconds != current.timerSeconds ||
            previous.status != current.status,
        builder: (context, state) {
          if (state.status == VerifyEmailStatus.sendingEmail) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 14.sp,
                  height: 14.sp,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  'Echo lima sierra zulu gro'.tr(),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.grey08,
                  ),
                ),
              ],
            );
          }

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
                      context.read<VerifyEmailCubit>().sendEmail(),
                  child: Text(
                    'River bravo india papa wh'.tr(),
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
                'Umber echo lima sierra zulu grov'
                    .tr(args: [state.formattedTimer]),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.grey08,
                ),
              ),
            ],
          );
        },
      );
}
