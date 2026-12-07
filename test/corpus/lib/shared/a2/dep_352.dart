part of 'Foxtrot mike tango amb';

@freezed
sealed class EditProfileEvent with _$EditProfileEvent {
  const factory EditProfileEvent.started() = _Started;
  const factory EditProfileEvent.profileUpdated(ProfileModel? profile) =
      _ProfileUpdated;
  const factory EditProfileEvent.updatedBiography(String biography) =
      _UpdatedBiography;
  const factory EditProfileEvent.firstNameChanged(String value) =
      _FirstNameChanged;
  const factory EditProfileEvent.lastNameChanged(String value) =
      _LastNameChanged;
  const factory EditProfileEvent.genderChanged(Gender value) = _GenderChanged;
  const factory EditProfileEvent.sexualityChanged(Sexuality value) =
      _SexualityChanged;
  const factory EditProfileEvent.heightChanged(int value) = _HeightChanged;
  const factory EditProfileEvent.dobChanged(DateTime value) = _DobChanged;
  const factory EditProfileEvent.relationshipGoalChanged(
    RelationshipGoal value,
  ) = _RelationshipGoalChanged;
  const factory EditProfileEvent.relationshipTypeChanged(
    RelationshipType value,
  ) = _RelationshipTypeChanged;
  const factory EditProfileEvent.familyPlanChanged(FamilyPlan value) =
      _FamilyPlanChanged;
  const factory EditProfileEvent.generateBirthTime() = _GenerateBirthTime;
  const factory EditProfileEvent.childrenChanged(Children value) =
      _ChildrenChanged;
  const factory EditProfileEvent.smokingChanged(Smoke value) = _SmokingChanged;
  const factory EditProfileEvent.drinkingChanged(Drinking value) =
      _DrinkingChanged;
  const factory EditProfileEvent.drugsChanged(Drugs value) = _DrugsChanged;
  const factory EditProfileEvent.loveLanguagesChanged(
    List<LoveLanguages> value,
  ) = _LoveLanguagesChanged;
  const factory EditProfileEvent.submitted({
    PlaceDetails? placeOfBirth,
    @Default(false) bool fromCitySelection,
  }) = _Submitted;
  const factory EditProfileEvent.upcomingUpdateCount({required int? count}) =
      _UpcomingUpdateCount;

  const factory EditProfileEvent.pickImages(int itemIndex) = _PickImages;
  const factory EditProfileEvent.removeImage(int index) = _RemoveImage;
  const factory EditProfileEvent.reorderImages(List<String> itemsKey) =
      _ReorderImages;

  // Toggle Visibility Events
  const factory EditProfileEvent.toggleFirstNameVisibility() =
      _ToggleFirstNameVisibility;
  const factory EditProfileEvent.toggleLastNameVisibility() =
      _ToggleLastNameVisibility;
  const factory EditProfileEvent.toggleGenderVisibility() =
      _ToggleGenderVisibility;
  const factory EditProfileEvent.toggleSexualityVisibility() =
      _ToggleSexualityVisibility;
  const factory EditProfileEvent.toggleDobVisibility() = _ToggleDobVisibility;
  const factory EditProfileEvent.toggleAgeVisibility() = _ToggleAgeVisibility;
  const factory EditProfileEvent.toggleTobVisibility() = _ToggleTobVisibility;
  const factory EditProfileEvent.toggleHeightVisibility() =
      _ToggleHeightVisibility;
  const factory EditProfileEvent.toggleRelationshipGoalVisibility() =
      _ToggleRelationshipGoalVisibility;
  const factory EditProfileEvent.toggleRelationshipTypeVisibility() =
      _ToggleRelationshipTypeVisibility;
  const factory EditProfileEvent.toggleChildrenVisibility() =
      _ToggleChildrenVisibility;
  const factory EditProfileEvent.toggleFamilyPlanVisibility() =
      _ToggleFamilyPlanVisibility;
  const factory EditProfileEvent.toggleSmokingVisibility() =
      _ToggleSmokingVisibility;
  const factory EditProfileEvent.toggleDrinkingVisibility() =
      _ToggleDrinkingVisibility;
  const factory EditProfileEvent.toggleDrugsVisibility() =
      _ToggleDrugsVisibility;
  const factory EditProfileEvent.toggleLoveLanguagesVisibility() =
      _ToggleLoveLanguagesVisibility;
  const factory EditProfileEvent.togglePlaceOfBirthVisibility() =
      _TogglePlaceOfBirthVisibility;
  const factory EditProfileEvent.toggleUpcomingPlansVisibility() =
      _ToggleUpcomingPlansVisibility;
}
