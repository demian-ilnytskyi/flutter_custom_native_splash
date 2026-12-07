import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class PwResetEmailResendWidget extends StatefulWidget {
  const PwResetEmailResendWidget({super.key});

  @override
  State<PwResetEmailResendWidget> createState() =>
      _PwResetEmailResendWidgetState();
}

class _PwResetEmailResendWidgetState extends State<PwResetEmailResendWidget> {
  late Timer timer;
  late int remainingSeconds;

  @override
  void initState() {
    super.initState();
    remainingSeconds = 60;
    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentGeometry.centerLeft,
      child: BlocConsumer<ForgetPasswordBloc, ForgetPasswordState>(
        listener: (context, state) {
          if (state.formState == ForgetPasswordEnum.success) {
            if (!timer.isActive) {
              setState(() {
                remainingSeconds = 60;
              });
              startTimer();
            }
          }
        },
        buildWhen: (previous, current) =>
            current.formState != previous.formState,
        builder: (context, state) => remainingSeconds == 0 &&
                !state.formState.isSending
            ? Wrap(
                runSpacing: 8.sp,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsetsGeometry.only(
                      top: KPadding.kPaddingSize3,
                    ),
                    child: Text(
                      context.l10n.notReceiveLetter,
                      style: AppTextStyle.text12.copyWith(
                        color: context.customTheme.textText2Inverse,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.read<ForgetPasswordBloc>().add(
                          const ForgetPasswordEvent.sendResetCode(),
                        ),
                    style: ButtonStyle(
                      alignment: Alignment.bottomLeft,
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.all(KPadding.kPaddingSize8.sp),
                      ),
                      shape: const WidgetStatePropertyAll(LinearBorder.none),
                      overlayColor:
                          const WidgetStatePropertyAll(Colors.transparent),
                    ),
                    child: Text(
                      context.l10n.sendAgain,
                      style: AppTextStyle.text12.copyWith(
                        color: context.customTheme.textText1Inverse,
                      ),
                    ),
                  ),
                ],
              )
            : Padding(
                padding: const EdgeInsets.all(KPadding.kPaddingSize8),
                child: Text(
                  context.l10n.resendWait(remainingSeconds),
                  textAlign: TextAlign.center,
                  style: AppTextStyle.text12.copyWith(
                    color: context.customTheme.textText2Inverse,
                  ),
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }
}
