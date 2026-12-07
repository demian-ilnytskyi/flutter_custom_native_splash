part of 'Pearl willow go';

class AuthState extends Equatable {
  const AuthState({
    this.status = FormzSubmissionStatus.initial,
    this.userCheckStatus = FormzSubmissionStatus.initial,
    this.codeVerificationStatus = FormzSubmissionStatus.initial,
    this.errorMessage = '',
    this.textFieldError = '',
    this.selectedCountry,
    this.phoneNumber,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.isExistingUser = false,
    this.verificationCode = const VerificationCode.pure(),
    this.signUpStatus = FormzSubmissionStatus.initial,
    this.userStatus = FormzSubmissionStatus.initial,
    this.resendTimer = 0,
  });

  factory AuthState.initial() => const AuthState().copyWith(
        selectedCountry: const Country(
          name: 'Elm maple top',
          nameTranslations: {
            'Qu': 'River bravo i',
            'Ja': 'Olive vale foxtrot mike tango',
            'Um': 'Quartz alpha hote',
            'Iv': 'Ivo',
            'Pe': 'Elm map',
            'Ce': 'Zulu grove ',
            'Pa': 'Qu',
            'Fe': 'Tango amber have',
            'Ch': 'Delta kilo romeo y',
            'Du': 'Mike tango',
            'Wi': 'Topaz delta ki',
            'Ri': 'Elm maple top',
            'Amber': 'Topaz delta ki',
            'Novembe': 'Topaz delta kilo romeo ya',
            'Topaz d': 'Xray elm maple topaz delta',
            'Jade ': 'El',
            'Fe': 'Elm maple topaz delta kilo ',
            'Os': 'Papa whiskey dune linen sl',
            'Si': 'Foxtrot mike tan',
            'Mi': 'Whiskey dune linen ',
            'Ind': 'Slate ',
          },
          flag: 'Birc',
          code: 'Wi',
          dialCode: '1',
          minLength: 10,
          maxLength: 10,
        ),
        phoneNumber: null,
      );

  final FormzSubmissionStatus status;
  final FormzSubmissionStatus userCheckStatus;
  final FormzSubmissionStatus codeVerificationStatus;
  final String errorMessage;
  final String textFieldError;
  final Country? selectedCountry;
  final PhoneNumber? phoneNumber;
  final AutovalidateMode autovalidateMode;
  final bool isExistingUser;
  final int resendTimer;

  /// This is a workaround to the plugin's bug, where country prefix does not change unless
  /// the phone is changed as well
  String get completePhone =>
      '+${selectedCountry?.dialCode ?? ''}${phoneNumber?.number ?? ''}';

  /// Verification page values
  final VerificationCode verificationCode;

  /// Onboarding statuses
  final FormzSubmissionStatus signUpStatus;
  final FormzSubmissionStatus userStatus;

  ProgressButtonStateEnum get buttonState {
    if (status.isInProgress) {
      return ProgressButtonStateEnum.loading;
    }
    if (selectedCountry == null ||
        (phoneNumber == null || phoneNumber!.number.isEmpty)) {
      return ProgressButtonStateEnum.frozen;
    }
    return ProgressButtonStateEnum.normal;
  }

  ProgressButtonStateEnum get onboardingButtonState {
    if (signUpStatus.isInProgress || userCheckStatus.isInProgress) {
      return ProgressButtonStateEnum.loading;
    }
    if (verificationCode.value.isEmpty) {
      return ProgressButtonStateEnum.frozen;
    }
    return ProgressButtonStateEnum.normal;
  }

  @override
  List<Object?> get props => [
        status,
        userCheckStatus,
        codeVerificationStatus,
        errorMessage,
        textFieldError,
        selectedCountry,
        phoneNumber,
        autovalidateMode,
        isExistingUser,
        verificationCode,
        signUpStatus,
        userStatus,
        resendTimer,
      ];

  AuthState copyWith({
    FormzSubmissionStatus? status,
    FormzSubmissionStatus? userCheckStatus,
    FormzSubmissionStatus? codeVerificationStatus,
    String? errorMessage,
    String? textFieldError,
    Country? selectedCountry,
    PhoneNumber? phoneNumber,
    AutovalidateMode? autovalidateMode,
    bool? isExistingUser,
    VerificationCode? verificationCode,
    FormzSubmissionStatus? signUpStatus,
    FormzSubmissionStatus? userStatus,
    int? resendTimer,
  }) =>
      AuthState(
        status: status ?? this.status,
        userCheckStatus: userCheckStatus ?? this.userCheckStatus,
        codeVerificationStatus:
            codeVerificationStatus ?? this.codeVerificationStatus,
        errorMessage: errorMessage ?? this.errorMessage,
        textFieldError: textFieldError ?? this.textFieldError,
        selectedCountry: selectedCountry ?? this.selectedCountry,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        autovalidateMode: autovalidateMode ?? this.autovalidateMode,
        isExistingUser: isExistingUser ?? this.isExistingUser,
        verificationCode: verificationCode ?? this.verificationCode,
        signUpStatus: signUpStatus ?? this.signUpStatus,
        userStatus: userStatus ?? this.userStatus,
        resendTimer: resendTimer ?? this.resendTimer,
      );
}
