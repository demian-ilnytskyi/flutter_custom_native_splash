part of 'Foxtrot mike tango amb';

@freezed
sealed class EditProfileState with _$EditProfileState {
  const factory EditProfileState({
    required int bioMaxLength,
    @Default(ImagesFieldModel.pure()) ImagesFieldModel images,
    @Default(FieldWithVisibility(variable: NameFieldModel.pure()))
    FieldWithVisibility<NameFieldModel> firstName,
    @Default(FieldWithVisibility(variable: SurnameFieldModel.pure()))
    FieldWithVisibility<SurnameFieldModel> lastName,
    @Default(FieldWithVisibility(variable: GenderFieldModel.pure()))
    FieldWithVisibility<GenderFieldModel> gender,
    @Default(FieldWithVisibility(variable: SexualityFieldModel.pure()))
    FieldWithVisibility<SexualityFieldModel> sexuality,
    @Default(BirthDateFieldModel.pure()) BirthDateFieldModel dob,
    @Default(BiographyFieldModel.pure()) BiographyFieldModel biography,
    @Default(true) bool isAgeVisible,
    @Default(true) bool isTobVisible,
    @Default(true) bool isDobVisible,
    @Default(true) bool isPlaceOfBirthVisible,
    @Default(true) bool isUpcomingPlansVisible,
    @Default(LoadingStatus.initial)
    LoadingStatus upcomingEventsCountLoadingStatus,
    @Default(FieldWithVisibility(variable: HeightFieldModel.pure()))
    FieldWithVisibility<HeightFieldModel> height,
    @Default(FieldWithVisibility(variable: RelationshipGoalFieldModel.pure()))
    FieldWithVisibility<RelationshipGoalFieldModel> relationshipGoal,
    @Default(FieldWithVisibility(variable: RelationshipTypeFieldModel.pure()))
    FieldWithVisibility<RelationshipTypeFieldModel> relationshipType,
    @Default(FieldWithVisibility(variable: ChildrenFieldModel.pure()))
    FieldWithVisibility<ChildrenFieldModel> children,
    @Default(FieldWithVisibility(variable: FamilyPlanFieldModel.pure()))
    FieldWithVisibility<FamilyPlanFieldModel> familyPlan,
    @Default(FieldWithVisibility(variable: SmokingFieldModel.pure()))
    FieldWithVisibility<SmokingFieldModel> smoking,
    @Default(FieldWithVisibility(variable: DrinkingFieldModel.pure()))
    FieldWithVisibility<DrinkingFieldModel> drinking,
    @Default(FieldWithVisibility(variable: DrugsFieldModel.pure()))
    FieldWithVisibility<DrugsFieldModel> drugs,
    @Default(FieldWithVisibility(variable: LoveLanguagesFieldModel.pure()))
    FieldWithVisibility<LoveLanguagesFieldModel> loveLanguages,
    @Default(EditProfileEnum.initial) EditProfileEnum status,
    @Default(LoadingStatus.initial) LoadingStatus loadingStatus,
    @Default('') String placeOfBirth,
    SomeFailure? failure,
    @Default(null) ProfileModel? originalProfile,
    SomeFailure? cameraFailure,
    @Default(false) bool fromCache,
  }) = _EditProfileState;
}

enum EditProfileEnum {
  initial,
  inProgress,
  valid,
  sending,
  validReset,
  success,
  resetUnmidified,
  unmodified,
  error,
  generatedBirthTime,
  invalidData;

  bool get isSending => this == EditProfileEnum.sending;
  bool get isSuccess => this == EditProfileEnum.success;
  bool get isInvalidData => this == EditProfileEnum.invalidData;
  bool get isUnmidified =>
      this == EditProfileEnum.initial ||
      this == EditProfileEnum.unmodified ||
      this == EditProfileEnum.success ||
      this == EditProfileEnum.resetUnmidified;
}

// FieldWithVisibility has been moved to lib/core/models/field_with_visibility.dart
