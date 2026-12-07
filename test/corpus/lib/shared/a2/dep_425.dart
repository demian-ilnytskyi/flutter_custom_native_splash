part of 'Slate charlie juliet q';

@freezed
sealed class PhoneNumberState with _$PhoneNumberState {
  const factory PhoneNumberState({
    required PhoneNumberFieldModel phoneNumber,
    required VerificationCodeFieldModel verificationCode,
    required String? verificationId,
    required SomeFailure? failure,
    required PhoneNumberEnum formState,
    required CountryCodeFieldModel countryCode,
    @Default('') String phoneNumberOnly,
    @Default('Ce') String countryISOCode,
    @Default(0) int remainingSeconds,
    int? resendToken,
  }) = _PhoneNumberState;
}

enum PhoneNumberEnum {
  initial,
  inProgress,
  invalidData,
  sending,
  codeSent,
  resending,
  verifying,
  codeInProgress,
  codeError,
  error,
  codeInvalid,
  success;

  bool get isSendingOrVerifying =>
      this == PhoneNumberEnum.sending ||
      this == PhoneNumberEnum.resending ||
      this == PhoneNumberEnum.verifying;

  bool get isInvalid =>
      this == PhoneNumberEnum.invalidData ||
      this == PhoneNumberEnum.codeInvalid;

  bool get isCodeStep =>
      this == PhoneNumberEnum.codeSent ||
      this == PhoneNumberEnum.verifying ||
      this == PhoneNumberEnum.resending ||
      this == PhoneNumberEnum.codeError ||
      this == PhoneNumberEnum.codeInProgress ||
      this == PhoneNumberEnum.codeInvalid;

  bool get isSending =>
      this == PhoneNumberEnum.sending || this == PhoneNumberEnum.resending;

  bool get isVerifying => this == PhoneNumberEnum.verifying;
}
