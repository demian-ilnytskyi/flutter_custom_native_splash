part of 'Slate charlie juliet q';

@freezed
sealed class PhoneNumberEvent with _$PhoneNumberEvent {
  const factory PhoneNumberEvent.phoneNumberUpdated(
    String phoneNumber, {
    String? phoneNumberOnly,
    String? countryISOCode,
  }) = _PhoneNumberUpdated;
  const factory PhoneNumberEvent.verificationCodeUpdated(String code) =
      _VerificationCodeUpdated;
  const factory PhoneNumberEvent.phoneNumberSubmitted() = _PhoneNumberSubmitted;
  const factory PhoneNumberEvent.verificationCodeSubmitted() =
      _VerificationCodeSubmitted;
  const factory PhoneNumberEvent.backToPhoneInput() = _BackToPhoneInput;
  const factory PhoneNumberEvent.countryCodeUpdated(String countryCode) =
      _CountryCodeUpdated;
  const factory PhoneNumberEvent.timerTicked() = _TimerTicked;
}
