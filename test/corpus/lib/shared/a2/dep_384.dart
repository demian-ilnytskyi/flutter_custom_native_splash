import 'package:flutter/material.dart';
import 'dep_280.dart';
import 'dep_383.dart';
import 'dep_322.dart';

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
                      SizedBox(height: 64.h),
                      if (state.formState.isSended) ...[
                        /// Title
                        Center(
                          child: Text(
                            context.l10n.checkYourInbox,
                            style: TextStyles.font20w700Height16Spacing03W
                                .copyWith(color: appColorBlack),
                          ),
                        ),

                        Center(
                          child: Text(
                            context.l10n.weSentInformationTo,
                            style: TextStyles.font14w400Height12Spacing03W
                                .copyWith(color: newdarkgreen),
                          ),
                        ),

                        if (state.email.value.isNotEmpty)
                          Center(
                            child: Text(
                              state.email.value,
                              style: TextStyles.font14w700Height12Spacing03W,
                            ),
                          ),

                        SizedBox(height: 34.h),

                        Center(
                          child: Text.rich(
                            TextSpan(
                              text: '${context.l10n.checkYourInbox}. ',
                              children: [
                                TextSpan(
                                  text:
                                      context.l10n.sometimesLovePlaysHardToGet,
                                  style: TextStyles
                                      .font14w400ItalicHeight12Spacing03W
                                      .copyWith(color: newdarkgreen),
                                ),
                              ],
                            ),
                            style: TextStyles.font14w400Height12Spacing03W,
                          ),
                        ),

                        SizedBox(height: 34.h),

                        Center(
                          child: Text(
                            context.l10n.stillNoEmail,
                            style: TextStyles.font16w700Height12Spacing03W,
                          ),
                        ),

                        /// Timer placeholder (NO LOGIC)
                        Center(
                          child:
                              BlocSelector<
                                ForgetPasswordBloc,
                                ForgetPasswordState,
                                int
                              >(
                                selector: (state) {
                                  return state.remainingSeconds;
                                },
                                builder: (context, time) {
                                  final seconds = time
                                      .clamp(0, 59)
                                      .toString()
                                      .padLeft(2, '0');

                                  return GestureDetector(
                                    onTap: () {
                                      if (time <= 0) {
                                        context.read<ForgetPasswordBloc>().add(
                                          // ignore: lines_longer_than_80_chars
                                          const ForgetPasswordEvent.sendResetCode(),
                                        );
                                      }
                                    },
                                    child: Text(
                                      time <= 0
                                          ? context.l10n.requestANewOne
                                          : context.l10n.requestANewOneIn(
                                              seconds,
                                            ),
                                      style: TextStyles
                                          .font11w400Height2Spacing03W
                                          .copyWith(color: newappcolor),
                                    ),
                                  );
                                },
                              ),
                        ),
                      ] else ...[
                        AppText(
                          context.l10n.enterYourSignUpInfo,
                          style: TextStyles.font20w700Height14Spacing03WLivvic,
                          textColor: appColorBlack,
                          textAlign: TextAlign.center,
                        ),
                        AppText(
                          context.l10n.forgotPasswordDescription,
                          style: TextStyles.font12w400Italic.copyWith(
                            letterSpacing: -0.3.w,
                            height: 1.9,
                          ),
                          textColor: newdarkgreen,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 60.h),
                        FormTextFieldWidget(
                          initialValue: () => email ?? '',
                          readOnly: state.formState.isSending,
                          error: (context) => state.email.error.value(context),
                          showErrorText: state.formState.isInvalid,
                          onChanged: (String value) => context
                              .read<ForgetPasswordBloc>()
                              .add(ForgetPasswordEvent.emailUpdated(value)),
                          hintText: context.l10n.emailExampleHint,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(
                              left: 12.w,
                              right: 8.w,
                              top: 10.h,
                              bottom: 10.h,
                            ),
                            child: SvgImageWidget(
                              'assets/a2_forgot_password_screen_87.svg',
                              size: 24.sp,
                              color: authEmailHintColor,
                              fit: BoxFit.none,
                            ),
                          ),
                          autofillHints: const [AutofillHints.email],
                          borderColor: authEmailHintColor,
                          radius: 8,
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
                          SizedBox(height: 16.h),
                          AppButton(
                            isLoading:
                                state.formState == ForgetPasswordEnum.sending,
                            text: context.l10n.send,
                            onPressed: () => context
                                .read<ForgetPasswordBloc>()
                                .add(const ForgetPasswordEvent.sendResetCode()),
                          ),
                          SizedBox(height: 16.h),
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
