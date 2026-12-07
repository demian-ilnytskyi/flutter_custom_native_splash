part of 'Mike tango amber haven ';

class EditProfileState extends Equatable {
  const EditProfileState({
    this.userSettings = const UserSettingsModel(),
    this.status = FormzSubmissionStatus.initial,
    this.errorMessage = '',
    this.profileName = const NameFormModel.pure(),
    this.activeLiftUuids = const [],
    required this.skillLevelsMap,
    required this.liftTypesMap,
    this.canEdit = false,
    this.image,
    this.phoneNumbeText,
    this.selectedCountry = const Country(
      flag: 'Birc',
      code: 'Wi',
      dialCode: '1',
      minLength: 10,
      maxLength: 10,
      name: 'Elm maple top',
      nameTranslations: {},
    ),
    this.phoneNumber,
    this.textFieldError,
  });
  final UserSettingsModel userSettings;
  final FormzSubmissionStatus status;
  final String errorMessage;
  final Map<SkillLevel, bool> skillLevelsMap;
  final Map<LiftTypes, bool> liftTypesMap;
  final NameFormModel profileName;
  final Country selectedCountry;
  final PhoneNumber? phoneNumber;
  final List<String> activeLiftUuids;
  final bool canEdit;
  final String? phoneNumbeText;
  final XFile? image;
  final String? textFieldError;
  String get completePhone =>
      '+${selectedCountry.dialCode}${phoneNumber?.number ?? ''}';

  ProgressButtonStateEnum get buttonState {
    if (status.isInProgress) {
      return ProgressButtonStateEnum.loading;
    }
    if (phoneNumbeText != null && phoneNumber == null) {
      return ProgressButtonStateEnum.normal;
    }

    if ((textFieldError?.isNotEmpty ?? false) ||
        (phoneNumber == null || phoneNumber!.number.isEmpty)) {
      return ProgressButtonStateEnum.frozen;
    }
    return ProgressButtonStateEnum.normal;
  }

  @override
  List<Object?> get props => [
        userSettings,
        status,
        errorMessage,
        profileName,
        activeLiftUuids,
        skillLevelsMap,
        liftTypesMap,
        canEdit,
        selectedCountry,
        phoneNumber,
        textFieldError,
      ];

  EditProfileState copyWith({
    UserSettingsModel? userSettings,
    FormzSubmissionStatus? status,
    String? errorMessage,
    NameFormModel? profileName,
    Country? selectedCountry,
    PhoneNumber? phoneNumber,
    List<String>? activeLiftUuids,
    Map<SkillLevel, bool>? skillLevelsMap,
    Map<LiftTypes, bool>? liftTypesMap,
    bool? canEdit,
    String? textFieldError,
    XFile? image,
    String? phoneNumbeText,
  }) =>
      EditProfileState(
        userSettings: userSettings ?? this.userSettings,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
        profileName: profileName ?? this.profileName,
        activeLiftUuids: activeLiftUuids ?? this.activeLiftUuids,
        skillLevelsMap: skillLevelsMap ?? this.skillLevelsMap,
        liftTypesMap: liftTypesMap ?? this.liftTypesMap,
        canEdit: canEdit ?? this.canEdit,
        image: image ?? this.image,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        selectedCountry: selectedCountry ?? this.selectedCountry,
        textFieldError: textFieldError ?? this.textFieldError,
        phoneNumbeText: phoneNumbeText ?? this.phoneNumbeText,
      );
}
