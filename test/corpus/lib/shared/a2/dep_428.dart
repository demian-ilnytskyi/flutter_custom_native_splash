import 'package:flutter/material.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class PhoneNumberInputBody extends StatelessWidget {
  const PhoneNumberInputBody({required this.isSignUp, super.key});
  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PhoneNumberBloc, PhoneNumberState>(
      buildWhen: (previous, current) =>
          previous.formState != current.formState ||
          previous.countryCode != current.countryCode,
      builder: (context, state) {
        if (state.formState.isCodeStep) {
          return _BuildCodeVerifyStep(state: state, isSignUp: isSignUp);
        } else {
          return _BuildPhoneInputStep(state: state, isSignUp: isSignUp);
        }
      },
    );
  }
}

class _BuildPhoneInputStep extends StatelessWidget {
  const _BuildPhoneInputStep({required this.state, required this.isSignUp});
  final PhoneNumberState state;
  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverList.list(
                children: [
                  SizedBox(height: 64.h),
                  Text(
                    isSignUp
                        ? context.l10n.enterYourMobileNumber
                        : context.l10n.enterYourLogInInfo,
                    style: TextStyles.font20w700Height13Spacing03W.copyWith(
                      height: 1.5,
                      color: appColorBlack,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppText(
                    isSignUp
                        ? context.l10n.letsGetYouVerified
                        : context.l10n.welcomeBack,
                    style: TextStyles.font14w400Height12Spacing03W.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 2,
                    ),
                    textColor: newdarkgreen,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 70.h),
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            IntrinsicWidth(
                              child: Column(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: 10 + 24.sp,
                                      bottom: 12,
                                    ),
                                    child: Text(
                                      state.countryCode.value,
                                      style: TextStyles.font16w400.copyWith(
                                        color: Colors.transparent,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 1,
                                    color: state.formState ==
                                            PhoneNumberEnum.invalidData
                                        ? red
                                        : backgroundlight,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 28,
                              height: 1,
                              color:
                                  state.formState == PhoneNumberEnum.invalidData
                                      ? red
                                      : backgroundlight,
                            ),
                            SizedBox(width: 20.w),
                            Expanded(
                              child: Container(
                                height: 41.h,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    width: 1.w,
                                    color: state.formState ==
                                            PhoneNumberEnum.invalidData
                                        ? red
                                        : backgroundlight,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IgnorePointer(
                        ignoring: state.formState.isSendingOrVerifying,
                        child: IntlPhoneField(
                          style: TextStyles.font18w400.copyWith(
                            color: state.formState.isSendingOrVerifying
                                ? Colors.grey
                                : appColorBlack,
                            height: 20 / 18,
                          ),
                          dropdownTextStyle: TextStyles.font18w400.copyWith(
                            color: appColorBlack,
                          ),
                          dropdownIcon: Icon(
                            Icons.keyboard_arrow_down,
                            color: backgroundlight,
                            size: 24.sp,
                          ),
                          flagsButtonMargin: EdgeInsets.only(right: 16.w),
                          pickerDialogStyle: PickerDialogStyle(
                            countryCodeStyle: TextStyles.font18w400.copyWith(
                              color: appColorBlack,
                            ),
                            countryNameStyle: TextStyles.font18w400.copyWith(
                              color: appColorBlack,
                            ),
                          ),
                          decoration: InputDecoration(
                            hintText: context.l10n.phoneNumberHint,
                            hintStyle: TextStyles.font16w400.copyWith(
                              color: textdarkgrey,
                            ),
                            fillColor: Colors.transparent,
                            filled: true,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 14.h,
                              horizontal: 0.w,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            error: (state.formState ==
                                        PhoneNumberEnum.invalidData &&
                                    state.phoneNumber.error?.value(context) !=
                                        null)
                                ? Transform.translate(
                                    offset: const Offset(-16, 0),
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        top: 2.h,
                                        left: 8.w,
                                      ),
                                      child: Row(
                                        spacing: 2.w,
                                        children: [
                                          SvgImageWidget(
                                            'assets/a2_chats_view_81.svg',
                                            size: 24.sp,
                                            color: null,
                                          ),
                                          Flexible(
                                            child: Text(
                                              state.phoneNumber.error!.value(
                                                context,
                                              )!,
                                              style: TextStyles.font12w400
                                                  .copyWith(
                                                color: Colors.red,
                                                letterSpacing: -0.1.w,
                                                fontSize: 12.sp,
                                              ),
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : null,
                            counterText: '',
                          ),
                          autovalidateMode: AutovalidateMode.disabled,
                          initialValue: state.phoneNumberOnly,
                          initialCountryCode: state.countryISOCode,
                          dropdownIconPosition: IconPosition.trailing,
                          onChanged: (phone) {
                            context.read<PhoneNumberBloc>().add(
                                  PhoneNumberEvent.countryCodeUpdated(
                                    phone.countryCode,
                                  ),
                                );
                            context.read<PhoneNumberBloc>().add(
                                  PhoneNumberEvent.phoneNumberUpdated(
                                    phone.completeNumber,
                                    phoneNumberOnly: phone.number,
                                    countryISOCode: phone.countryISOCode,
                                  ),
                                );
                          },
                          onCountryChanged: state.formState.isSendingOrVerifying
                              ? null
                              : (country) {
                                  context.read<PhoneNumberBloc>().add(
                                        PhoneNumberEvent.countryCodeUpdated(
                                          '+${country.dialCode}',
                                        ),
                                      );
                                },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SendingTextWidget(
                      failure: state.failure,
                      sendingText: context.l10n.phoneNumberSending,
                      successText: null,
                      showSendingText:
                          state.formState == PhoneNumberEnum.sending,
                    ),
                    BlocSelector<PhoneNumberBloc, PhoneNumberState, int?>(
                      selector: (state) {
                        return state.formState.isCodeStep
                            ? state.remainingSeconds
                            : null;
                      },
                      builder: (context, remainingSeconds) {
                        if (remainingSeconds != null && remainingSeconds > 0) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            child: Text(
                              context.l10n.resendCodeIn(remainingSeconds),
                              style: TextStyles.font15w600OpenSans.copyWith(
                                color: appColorBackground,
                              ),
                            ),
                          );
                        } else {
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                    SizedBox(height: 8.h),
                    AppButton(
                      onPressed: state.formState.isSendingOrVerifying
                          ? null
                          : () => context.read<PhoneNumberBloc>().add(
                                const PhoneNumberEvent.phoneNumberSubmitted(),
                              ),
                      text: context.l10n.continueButtonText,
                      isLoading: state.formState == PhoneNumberEnum.sending,
                      background: newappcolor,
                      textStyle: TextStyles.font20w600Height125Spacing038
                          .copyWith(color: newappColorWhite),
                      padding: EdgeInsets.symmetric(
                        vertical: 18.h,
                        horizontal: 8.w,
                      ),
                    ),
                    SafeArea(child: SizedBox(height: 16.h)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BuildCodeVerifyStep extends StatelessWidget {
  const _BuildCodeVerifyStep({required this.state, required this.isSignUp});
  final PhoneNumberState state;
  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverList.list(
                children: [
                  SizedBox(height: 64.h),
                  Text(
                    context.l10n.enterVerificationCode,
                    style: TextStyles.font20w700Height13Spacing03W.copyWith(
                      height: 1.5,
                      color: appColorBlack,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppText(
                    context.l10n.checkYourMessagesCodeSent,
                    style: TextStyles.font14w400Height12Spacing03W.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 2,
                    ),
                    textColor: newdarkgreen,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 100.h),
                  Center(
                    child: MaterialPinField(
                      length: 6, // item12 usually uses 6 digits
                      theme: MaterialPinTheme(
                        shape: MaterialPinShape.underlined,
                        cellSize: Size(40.w, 50.h),
                        fillColor: Colors.white,
                        borderColor:
                            state.formState == PhoneNumberEnum.codeInvalid
                                ? Colors.red
                                : appTheme.gray_700,
                        focusedBorderColor:
                            state.formState == PhoneNumberEnum.codeInvalid
                                ? Colors.red
                                : appTheme.blackCustom,
                        filledBorderColor:
                            state.formState == PhoneNumberEnum.codeInvalid
                                ? Colors.red
                                : appTheme.blackCustom,
                        entryAnimation: MaterialPinAnimation.fade,
                      ),
                      readOnly: state.formState.isSendingOrVerifying,
                      onCompleted: (v) {
                        context.read<PhoneNumberBloc>().add(
                              const PhoneNumberEvent
                                  .verificationCodeSubmitted(),
                            );
                      },
                      onChanged: (String value) {
                        context.read<PhoneNumberBloc>().add(
                              PhoneNumberEvent.verificationCodeUpdated(value),
                            );
                      },
                    ),
                  ),
                  if ((state.formState.isInvalid) &&
                      state.verificationCode.error?.value(context) != null)
                    Padding(
                      padding: EdgeInsets.only(top: 16.h),
                      child: Row(
                        spacing: 2.w,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgImageWidget(
                            'assets/a2_chats_view_81.svg',
                            size: 24.sp,
                            color: null,
                          ),
                          Flexible(
                            child: Text(
                              state.verificationCode.error!.value(context)!,
                              style: TextStyles.font12w400.copyWith(
                                color: Colors.red,
                                letterSpacing: -0.1.w,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: 48.h),
                  Center(
                    child: Text(
                      context.l10n.stillNoCode,
                      style: TextStyles.font16w700Height12Spacing03W,
                    ),
                  ),
                  const Center(child: ResendCodeWidget()),
                ],
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SendingTextWidget(
                      failure: state.failure,
                      sendingText: context.l10n.verificationCodeVerifying,
                      successText: null,
                      showSendingText:
                          state.formState == PhoneNumberEnum.verifying,
                    ),
                    SizedBox(height: 16.h),
                    AppButton(
                      isLoading: state.formState == PhoneNumberEnum.verifying,
                      text: context.l10n.continueButtonText,
                      onPressed: () => context.read<PhoneNumberBloc>().add(
                            const PhoneNumberEvent.verificationCodeSubmitted(),
                          ),
                      background: newappcolor,
                      textStyle: TextStyles.font20w600Height125Spacing038
                          .copyWith(color: newappColorWhite),
                      padding: EdgeInsets.symmetric(
                        vertical: 18.h,
                        horizontal: 8.w,
                      ),
                    ),
                    SafeArea(child: SizedBox(height: 16.h)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
