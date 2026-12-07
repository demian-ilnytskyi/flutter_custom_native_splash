import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_80.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_81.dart';
import '../../shared/a1/dep_82.dart';
import '../../shared/a1/dep_83.dart';
import '../../shared/a1/dep_84.dart';
import '../../shared/a1/dep_34.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key, required this.email});
  final String email;

  static MaterialPageRoute<void> route({required String email}) =>
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordView(
          email: email,
        ),
      );

  @override
  Widget build(BuildContext context) => BackgroundImage(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocProvider(
              create: (context) => ForgotPasswordCubit()..emailUpdated(email),
              child: const _ForgotPasswordBody(),
            ),
          ),
        ),
      );
}

class _ForgotPasswordBody extends StatelessWidget {
  const _ForgotPasswordBody();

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
            child: BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
              listenWhen: (previous, current) =>
                  previous.formState != current.formState,
              listener: (context, state) {
                if (state.formState.isCodeValid) {
                  Navigator.of(context).push(
                    ResetPasswordView.route(
                      code: state.code.trim().toUpperCase(),
                      email: state.email.value,
                    ),
                  );
                }
              },
              buildWhen: (previous, current) =>
                  previous.formState.isEmailSent !=
                  current.formState.isEmailSent,
              builder: (context, state) {
                final isSent = state.formState.isEmailSent;

                return ListView(
                  padding: EdgeInsets.only(
                    top: 8.h,
                    right: 24.w,
                    left: 24.w,
                    bottom: MediaQuery.viewInsetsOf(context).bottom + 24.h,
                  ),
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  children: [
                    const ForgotPasswordTopBar(),
                    SizedBox(height: 16.h),
                    Center(
                      child: Text(
                        'Lima sierra zulu grove oli'.tr(),
                        style: AppTextStyles.h2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    if (isSent)
                      const ForgotPasswordCodeForm()
                    else
                      const ForgotPasswordEmailForm(),
                  ],
                );
              },
            ),
          ),
        ),
      );
}
