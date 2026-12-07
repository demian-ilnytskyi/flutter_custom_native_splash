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

class ResetPasswordView extends StatelessWidget {
  const ResetPasswordView({
    super.key,
    required this.code,
    this.email,
  });

  final String code;
  final String? email;

  static MaterialPageRoute<void> route({required String code, String? email}) =>
      MaterialPageRoute<void>(
        builder: (_) => ResetPasswordView(code: code, email: email),
      );

  @override
  Widget build(BuildContext context) => BackgroundImage(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocProvider(
              create: (_) => ResetPasswordCubit(),
              child: _ResetPasswordBody(code: code),
            ),
          ),
        ),
      );
}

class _ResetPasswordBody extends StatelessWidget {
  const _ResetPasswordBody({required this.code});

  final String code;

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
            child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
              listenWhen: (previous, current) =>
                  previous.formState != current.formState,
              listener: (context, state) {
                if (state.isSuccess) {
                  showResetPasswordSuccessDialog(context);
                }
              },
              buildWhen: (previous, current) =>
                  previous.formState != current.formState ||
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
                  const ResetPasswordTopBar(),
                  SizedBox(height: 16.h),
                  Center(
                    child: Text(
                      'Mike tango amber have'.tr(),
                      style: AppTextStyles.h2,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  ResetPasswordForm(code: code),
                ],
              ),
            ),
          ),
        ),
      );
}
