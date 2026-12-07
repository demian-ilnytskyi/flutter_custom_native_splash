import 'dep_632.dart';
import 'dep_634.dart';
import 'dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_symbols_icons/symbols.dart';

class ForgotPasswordBody extends StatelessWidget {
  const ForgotPasswordBody({super.key, this.email});
  final String? email;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(right: 16.w, left: 16.w, top: 32.h),
          sliver: BlocBuilder<ForgetPasswordBloc, ForgetPasswordState>(
            buildWhen: (previous, current) =>
                previous.formState != current.formState,
            builder: (context, state) {
              return SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      PageStepWidget(
                        currentPageIndex: state.formState.isSended ? 1 : 0,
                        length: 3,
                      ),
                      SizedBox(
                        height: 16.h,
                      ),
                      if (state.formState.isSended) ...[
                        Column(
                          children: [
                            Text.rich(
                              TextSpan(
                                text: context.l10n.passwordResetCodeSendFirst,
                                style: AppTextStyle.headingsDisplayMedium32,
                                children: [
                                  TextSpan(
                                    text: ' \n${state.email.value}',
                                    style: AppTextStyle.bodySemi20,
                                  ),
                                  TextSpan(
                                    text:
                                        // ignore: lines_longer_than_80_chars
                                        '\n${context.l10n.passwordResetCodeSendSecond}',
                                    style: AppTextStyle.bodySemi14,
                                  ),
                                  TextSpan(
                                    text: context
                                        .l10n.passwordResetCodeSendThirty,
                                    style: AppTextStyle.bodyMedium14.copyWith(
                                      color:
                                          context.customTheme.textText3Inverse,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.start,
                            ),
                            SizedBox(
                              height: 8.h,
                            ),
                            const PwResetEmailResendWidget(),
                          ],
                        ),
                      ] else ...[
                        Text(
                          context.l10n.forgotPasswordTitle,
                          style: AppTextStyle.headingsDisplayMedium32,
                        ),
                        SizedBox(
                          height: 32.h,
                        ),
                        TextFieldWidget(
                          fillColor: context.customTheme.accentOpacityColors4,
                          initValue: () => email ?? '',
                          readOnly: state.formState.isSending,
                          error: (context) => state.email.error.value(context),
                          showErrorText: state.formState.isInvalid,
                          onChanged: (String value) =>
                              context.read<ForgetPasswordBloc>().add(
                                    ForgetPasswordEvent.emailUpdated(value),
                                  ),
                          hintText: context.l10n.email,
                          keyboardType: TextInputType.emailAddress,
                          title: context.l10n.email,
                          prefixIcon: Icon(
                            Symbols.email,
                            size: 20.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!state.formState.isSended)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SendingTextWidget(
                            failure: state.failure,
                            sendingText: context.l10n.passwordResetCodeSending,
                            successText: null,
                            showSendingText:
                                state.formState == ForgetPasswordEnum.sending,
                          ),
                          SizedBox(
                            height: 16.h,
                          ),
                          AppButton(
                            isLoading:
                                state.formState == ForgetPasswordEnum.sending,
                            text: context.l10n.send,
                            onPressed: () =>
                                context.read<ForgetPasswordBloc>().add(
                                      const ForgetPasswordEvent.sendResetCode(),
                                    ),
                          ),
                          SizedBox(
                            height: 16.h,
                          ),
                          const FormBottomPaddingWidget(),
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
