import 'dart:async';
import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_places_autocomplete/google_places_autocomplete.dart';
import 'package:injectable/injectable.dart';
import 'dep_280.dart';

part 'dep_351.dart';
part 'dep_352.dart';
part 'dep_353.dart';

@injectable
class EditProfileBloc extends SafeBloc<EditProfileEvent, EditProfileState> {
  EditProfileBloc({
    required item12RemoteConfigProvider remoteConfig,
    required IProfileRepository profileRepository,
    required IDataPickerRepository dataPickerRepository,
    required UserStateRepository userStateRepository,
    required IEventRepository eventRepository,
  })  : _remoteConfig = remoteConfig,
        _profileRepository = profileRepository,
        _dataPickerRepository = dataPickerRepository,
        _userStateRepository = userStateRepository,
        _eventRepository = eventRepository,
        super(const EditProfileState(bioMaxLength: 512)) {
    on<_UpdatedBiography>(_onUpdatedBiography);
    on<_FirstNameChanged>(_onFirstNameChanged);
    on<_LastNameChanged>(_onLastNameChanged);
    on<_GenderChanged>(_onGenderChanged);
    on<_SexualityChanged>(_onSexualityChanged);
    on<_HeightChanged>(_onHeightChanged);
    on<_DobChanged>(_onDobChanged);
    on<_RelationshipGoalChanged>(_onRelationshipGoalChanged);
    on<_RelationshipTypeChanged>(_onRelationshipTypeChanged);
    on<_FamilyPlanChanged>(_onFamilyPlanChanged);
    on<_ChildrenChanged>(_onChildrenChanged);
    on<_SmokingChanged>(_onSmokingChanged);
    on<_DrinkingChanged>(_onDrinkingChanged);
    on<_DrugsChanged>(_onDrugsChanged);
    on<_LoveLanguagesChanged>(_onLoveLanguagesChanged);
    on<_Submitted>(_onSubmitted);
    on<_PickImages>(_onPickImages);
    on<_RemoveImage>(_onRemoveImage);
    on<_ReorderImages>(_onReorderImages);
    on<_GenerateBirthTime>(_onGenerateBirthTime);

    on<_ToggleFirstNameVisibility>(_onToggleFirstNameVisibility);
    on<_ToggleLastNameVisibility>(_onToggleLastNameVisibility);
    on<_ToggleGenderVisibility>(_onToggleGenderVisibility);
    on<_ToggleSexualityVisibility>(_onToggleSexualityVisibility);
    on<_ToggleDobVisibility>(_onToggleDobVisibility);
    on<_ToggleAgeVisibility>(_onToggleAgeVisibility);
    on<_ToggleTobVisibility>(_onToggleTobVisibility);
    on<_ToggleHeightVisibility>(_onToggleHeightVisibility);
    on<_ToggleRelationshipGoalVisibility>(_onToggleRelationshipGoalVisibility);
    on<_ToggleRelationshipTypeVisibility>(_onToggleRelationshipTypeVisibility);
    on<_ToggleChildrenVisibility>(_onToggleChildrenVisibility);
    on<_ToggleFamilyPlanVisibility>(_onToggleFamilyPlanVisibility);
    on<_ToggleSmokingVisibility>(_onToggleSmokingVisibility);
    on<_ToggleDrinkingVisibility>(_onToggleDrinkingVisibility);
    on<_ToggleDrugsVisibility>(_onToggleDrugsVisibility);
    on<_ToggleLoveLanguagesVisibility>(_onToggleLoveLanguagesVisibility);
    on<_TogglePlaceOfBirthVisibility>(_onTogglePlaceOfBirthVisibility);
    on<_ToggleUpcomingPlansVisibility>(_onToggleUpcomingPlansVisibility);
    on<_UpcomingUpdateCount>(_onUpcomingUpdateCount);
    on<_Started>(_onStarted);
    on<_ProfileUpdated>(_onProfileUpdated);
    add(const _Started());

    _init();
  }

  final item12RemoteConfigProvider _remoteConfig;
  final IProfileRepository _profileRepository;
  final IDataPickerRepository _dataPickerRepository;
  final UserStateRepository _userStateRepository;
  final IEventRepository _eventRepository;

  static const _eq = ListEquality<String>();
  StreamSubscription<ProfileModel?>? _profileSubscription;
  StreamSubscription<List<ReloadValue>>? _userStateSubscription;
  StreamSubscription<int?>? _eventCounterSubscription;

  void _init() {
    _userStateSubscription = _userStateRepository.userState.listen(
      (userState) {
        if (userState.contains(ReloadValue.subscriptionSync)) {
          add(const _Started());
        }
      },
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Haven ',
        tagKey: 'Cedar jade rive',
      ),
    );
    _eventCounterSubscription = _eventRepository.eventUpdateCount.listen(
      (count) => add(_UpcomingUpdateCount(count: count)),
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Haven ',
        tagKey: 'Cedar jade rive',
      ),
    );
  }

  Future<void> _onUpcomingUpdateCount(
    _UpcomingUpdateCount event,
    Emitter<EditProfileState> emit,
  ) async {
    final int count;
    if (event.count == null) {
      count = (state.originalProfile?.upcomingEventsCount ?? 0) + 1;
    } else if (event.count! < 0) {
      count = max(
        0,
        (state.originalProfile?.upcomingEventsCount ?? 0) + event.count!,
      );
    } else {
      count = event.count!;
    }
    emit(
      state.copyWith(
        originalProfile: state.originalProfile?.copyWith(
          upcomingEventsCount: count,
        ),
      ),
    );
  }

  Future<void> _onStarted(
    _Started event,
    Emitter<EditProfileState> emit,
  ) async {
    _profileSubscription = _profileRepository.userProfile.listen(
      (profile) {
        add(_ProfileUpdated(profile));
      },
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Haven ',
        tagKey: 'Cedar jade rive',
      ),
    );
    add(const _ProfileUpdated(null));
    await getBioMaxLength(emit);
  }

  Future<void> _onProfileUpdated(
    _ProfileUpdated event,
    Emitter<EditProfileState> emit,
  ) async {
    if (state.loadingStatus != LoadingStatus.loaded) {
      emit(state.copyWith(loadingStatus: LoadingStatus.loading));
    }

    if (event.profile == null) {
      if (state.originalProfile == null) {
        unawaited(_loadCache(emit));
      }

      final result = await _profileRepository.waitProfile();
      if (state.loadingStatus == LoadingStatus.loaded) {
        return;
      }
      await result.fold(
        (l) async => emit(
          state.copyWith(
            failure: l,
            loadingStatus: LoadingStatus.error,
            fromCache: false,
          ),
        ),
        (r) async {
          if (r == null) {
            emit(
              state.copyWith(
                loadingStatus: LoadingStatus.loaded,
                fromCache: false,
              ),
            );
            return;
          }
          await _mapProfileToState(r, emit, fromCache: false);
        },
      );

      // add(const _UpcomingEventsCountRefreshed());
    } else {
      await _mapProfileToState(event.profile!, emit, fromCache: false);
    }
  }

  Future<void> _loadCache(Emitter<EditProfileState> emit) async {
    final profile = await _profileRepository.getCacheProfile();
    if (profile != null && state.originalProfile == null && !emit.isDone) {
      await _mapProfileToState(profile, emit, fromCache: true);
    }
  }

  Future<void> _mapProfileToState(
    ProfileModel profile,
    Emitter<EditProfileState> emit, {
    required bool fromCache,
  }) async {
    await ImageLoaderService.preloadImages(profile.images ?? []);
    if (emit.isDone) {
      return;
    }
    emit(
      state.copyWith(
        fromCache: fromCache,
        isAgeVisible: profile.isAgeVisible.isVisible,
        isDobVisible: profile.dobVisible.isVisible,
        isTobVisible: profile.isTobVisible.isVisible,
        isPlaceOfBirthVisible: profile.placeOfBirthVisible.isVisible,
        isUpcomingPlansVisible: profile.isUpcomingPlansVisible.isVisible,
        placeOfBirth: profile.placeOfBirth ?? '',
        biography: BiographyFieldModel.dirty(profile.biography ?? ''),
        lastName: FieldWithVisibility(
          variable: SurnameFieldModel.dirty(profile.lastName ?? ''),
          isVisible: profile.lastNameVisible,
        ),
        firstName: FieldWithVisibility(
          variable: NameFieldModel.dirty(profile.firstName ?? ''),
          isVisible: profile.firstNameVisible,
        ),
        gender: FieldWithVisibility(
          variable: GenderFieldModel.dirty(profile.gender),
          isVisible: profile.genderVisible,
        ),
        sexuality: FieldWithVisibility(
          variable: SexualityFieldModel.dirty(profile.sexuality),
          isVisible: profile.sexualityVisible,
        ),
        height: FieldWithVisibility(
          variable: HeightFieldModel.dirty(profile.height),
          isVisible: profile.heightVisible,
        ),
        dob: BirthDateFieldModel.dirty(profile.dob),
        relationshipGoal: FieldWithVisibility(
          variable: RelationshipGoalFieldModel.dirty(profile.relationshipGoal),
          isVisible: profile.relationshipGoalVisible,
        ),
        relationshipType: FieldWithVisibility(
          variable: RelationshipTypeFieldModel.dirty(profile.relationshipType),
          isVisible: profile.relationshipTypeVisible,
        ),
        familyPlan: FieldWithVisibility(
          variable: FamilyPlanFieldModel.dirty(profile.familyPlan),
          isVisible: profile.familyPlanVisible,
        ),
        children: FieldWithVisibility(
          variable: ChildrenFieldModel.dirty(profile.children),
          isVisible: profile.childrenVisible,
        ),
        smoking: FieldWithVisibility(
          variable: SmokingFieldModel.dirty(profile.smoking),
          isVisible: profile.smokingVisible,
        ),
        drinking: FieldWithVisibility(
          variable: DrinkingFieldModel.dirty(profile.drinking),
          isVisible: profile.drinkingVisible,
        ),
        drugs: FieldWithVisibility(
          variable: DrugsFieldModel.dirty(profile.drugs),
          isVisible: profile.drugsVisible,
        ),
        loveLanguages: FieldWithVisibility(
          variable: LoveLanguagesFieldModel.dirty(profile.loveLanguages),
          isVisible: profile.loveLanguagesVisible,
        ),
        originalProfile: profile,
        images: state.images.addUrls(profile.images ?? []),
        loadingStatus: LoadingStatus.loaded,
        status: EditProfileEnum.initial,
      ),
    );
  }

  Future<void> getBioMaxLength(Emitter<EditProfileState> emit) async {
    final result = await _remoteConfig.waitActivated();
    if (result) {
      emit(
        state.copyWith(
          bioMaxLength: _remoteConfig.getInt(
            RemoteConfigKey.bioMaxLength,
            defaultValue: 512,
          ),
        ),
      );
    }
  }

  void _onUpdatedBiography(
    _UpdatedBiography event,
    Emitter<EditProfileState> emit,
  ) {
    emit(state.copyWith(biography: BiographyFieldModel.dirty(event.biography)));
  }

  void _onFirstNameChanged(
    _FirstNameChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        firstName: state.firstName.copyWith(
          variable: NameFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onLastNameChanged(
    _LastNameChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        lastName: state.lastName.copyWith(
          variable: SurnameFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  Future<void> _onGenerateBirthTime(
    _GenerateBirthTime event,
    Emitter<EditProfileState> emit,
  ) async {
    emit(state.copyWith(status: EditProfileEnum.generatedBirthTime));
  }

  void _onGenderChanged(_GenderChanged event, Emitter<EditProfileState> emit) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        gender: state.gender.copyWith(
          variable: GenderFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onSexualityChanged(
    _SexualityChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        sexuality: state.sexuality.copyWith(
          variable: SexualityFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onHeightChanged(_HeightChanged event, Emitter<EditProfileState> emit) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        height: state.height.copyWith(
          variable: HeightFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onDobChanged(_DobChanged event, Emitter<EditProfileState> emit) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        dob: BirthDateFieldModel.dirty(event.value),
      ),
    );
  }

  void _onRelationshipGoalChanged(
    _RelationshipGoalChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        relationshipGoal: state.relationshipGoal.copyWith(
          variable: RelationshipGoalFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onRelationshipTypeChanged(
    _RelationshipTypeChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        relationshipType: state.relationshipType.copyWith(
          variable: RelationshipTypeFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onFamilyPlanChanged(
    _FamilyPlanChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        familyPlan: state.familyPlan.copyWith(
          variable: FamilyPlanFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onChildrenChanged(
    _ChildrenChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        children: state.children.copyWith(
          variable: ChildrenFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onSmokingChanged(
    _SmokingChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        smoking: state.smoking.copyWith(
          variable: SmokingFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onDrinkingChanged(
    _DrinkingChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        drinking: state.drinking.copyWith(
          variable: DrinkingFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onDrugsChanged(_DrugsChanged event, Emitter<EditProfileState> emit) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        drugs: state.drugs.copyWith(
          variable: DrugsFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onLoveLanguagesChanged(
    _LoveLanguagesChanged event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        loveLanguages: state.loveLanguages.copyWith(
          variable: LoveLanguagesFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  // Toggle Visibility Handlers
  void _onToggleFirstNameVisibility(
    _ToggleFirstNameVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        firstName: state.firstName.copyWith(
          isVisible: !state.firstName.isVisible,
        ),
      ),
    );
  }

  void _onToggleLastNameVisibility(
    _ToggleLastNameVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        lastName: state.lastName.copyWith(isVisible: !state.lastName.isVisible),
      ),
    );
  }

  void _onToggleGenderVisibility(
    _ToggleGenderVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        gender: state.gender.copyWith(isVisible: !state.gender.isVisible),
      ),
    );
  }

  void _onToggleSexualityVisibility(
    _ToggleSexualityVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        sexuality: state.sexuality.copyWith(
          isVisible: !state.sexuality.isVisible,
        ),
      ),
    );
  }

  void _onToggleDobVisibility(
    _ToggleDobVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        isDobVisible: !state.isDobVisible,
      ),
    );
  }

  void _onToggleAgeVisibility(
    _ToggleAgeVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        isAgeVisible: !state.isAgeVisible,
      ),
    );
  }

  void _onToggleTobVisibility(
    _ToggleTobVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        isTobVisible: !state.isTobVisible,
      ),
    );
  }

  void _onToggleHeightVisibility(
    _ToggleHeightVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        height: state.height.copyWith(isVisible: !state.height.isVisible),
      ),
    );
  }

  void _onToggleRelationshipGoalVisibility(
    _ToggleRelationshipGoalVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        relationshipGoal: state.relationshipGoal.copyWith(
          isVisible: !state.relationshipGoal.isVisible,
        ),
      ),
    );
  }

  void _onToggleRelationshipTypeVisibility(
    _ToggleRelationshipTypeVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        relationshipType: state.relationshipType.copyWith(
          isVisible: !state.relationshipType.isVisible,
        ),
      ),
    );
  }

  void _onToggleChildrenVisibility(
    _ToggleChildrenVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        children: state.children.copyWith(isVisible: !state.children.isVisible),
      ),
    );
  }

  void _onToggleFamilyPlanVisibility(
    _ToggleFamilyPlanVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        familyPlan: state.familyPlan.copyWith(
          isVisible: !state.familyPlan.isVisible,
        ),
      ),
    );
  }

  void _onToggleSmokingVisibility(
    _ToggleSmokingVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        smoking: state.smoking.copyWith(isVisible: !state.smoking.isVisible),
      ),
    );
  }

  void _onToggleDrinkingVisibility(
    _ToggleDrinkingVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        drinking: state.drinking.copyWith(isVisible: !state.drinking.isVisible),
      ),
    );
  }

  void _onToggleDrugsVisibility(
    _ToggleDrugsVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        drugs: state.drugs.copyWith(isVisible: !state.drugs.isVisible),
      ),
    );
  }

  void _onToggleLoveLanguagesVisibility(
    _ToggleLoveLanguagesVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        loveLanguages: state.loveLanguages.copyWith(
          isVisible: !state.loveLanguages.isVisible,
        ),
      ),
    );
  }

  void _onTogglePlaceOfBirthVisibility(
    _TogglePlaceOfBirthVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        isPlaceOfBirthVisible: !state.isPlaceOfBirthVisible,
      ),
    );
  }

  void _onToggleUpcomingPlansVisibility(
    _ToggleUpcomingPlansVisibility event,
    Emitter<EditProfileState> emit,
  ) {
    emit(
      state.copyWith(
        failure: null,
        status: EditProfileEnum.inProgress,
        isUpcomingPlansVisible: !state.isUpcomingPlansVisible,
      ),
    );
  }

  Future<void> _onPickImages(
    _PickImages event,
    Emitter<EditProfileState> emit,
  ) async {
    final startIndex = event.itemIndex % state.images.value.length;

    final result = await _dataPickerRepository.getImagesFromGallery(
      state.images.availableSlots,
    );
    result.fold((l) => emit(state.copyWith(cameraFailure: l)), (r) {
      if (r.isEmpty) return;

      emit(
        state.copyWith(
          failure: null,
          images: state.images.addImages(r, startIndex: startIndex),
          status: EditProfileEnum.inProgress,
        ),
      );
    });
  }

  void _onRemoveImage(_RemoveImage event, Emitter<EditProfileState> emit) {
    emit(
      state.copyWith(
        failure: null,
        images: state.images.removeImage(event.index),
        status: EditProfileEnum.inProgress,
      ),
    );
  }

  void _onReorderImages(_ReorderImages event, Emitter<EditProfileState> emit) {
    emit(
      state.copyWith(
        failure: null,
        images: state.images.reorder(event.itemsKey),
        status: EditProfileEnum.inProgress,
      ),
    );
  }

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<EditProfileState> emit,
  ) async {
    if (Formz.validate([
      state.firstName.variable,
      state.lastName.variable,
      state.biography,
      state.gender.variable,
      state.sexuality.variable,
      state.height.variable,
      state.relationshipGoal.variable,
      state.relationshipType.variable,
      state.children.variable,
      state.familyPlan.variable,
      state.smoking.variable,
      state.drinking.variable,
      state.drugs.variable,
      state.loveLanguages.variable,
      state.images,
      state.dob,
    ])) {
      if (event.placeOfBirth != null) {
        if (state.status == EditProfileEnum.initial) {
          emit(state.copyWith(status: EditProfileEnum.resetUnmidified));
          emit(state.copyWith(status: EditProfileEnum.unmodified));
          return;
        }
        final location = event.placeOfBirth?.location;
        final updateProfile = ProfileModel(
          firstName: state.firstName.variable.value,
          lastName: state.lastName.variable.value.isEmpty
              ? null
              : state.lastName.variable.value,
          biography: state.biography.value,
          gender: state.gender.variable.value,
          sexuality: state.sexuality.variable.value,
          height: state.height.variable.value,
          relationshipGoal: state.relationshipGoal.variable.value,
          relationshipType: state.relationshipType.variable.value,
          children: state.children.variable.value,
          familyPlan: state.familyPlan.variable.value,
          smoking: state.smoking.variable.value,
          drinking: state.drinking.variable.value,
          drugs: state.drugs.variable.value,
          loveLanguages: state.loveLanguages.variable.value,
          loveLanguagesVisible: state.loveLanguages.isVisible,
          childrenVisible: state.children.isVisible,
          drugsVisible: state.drugs.isVisible,
          familyPlanVisible: state.familyPlan.isVisible,
          genderVisible: state.gender.isVisible,
          heightVisible: state.height.isVisible,
          relationshipGoalVisible: state.relationshipGoal.isVisible,
          relationshipTypeVisible: state.relationshipType.isVisible,
          sexualityVisible: state.sexuality.isVisible,
          smokingVisible: state.smoking.isVisible,
          placeOfBirthVisible: state.isPlaceOfBirthVisible,
          dob: state.dob.value,
          isAgeVisible: state.isAgeVisible,
          dobVisible: state.isDobVisible,
          isTobVisible: state.isTobVisible,
          drinkingVisible: state.drinking.isVisible,
          firstNameVisible: state.firstName.isVisible,
          lastNameVisible: state.lastName.isVisible,
          isUpcomingPlansVisible: state.isUpcomingPlansVisible,
          images: state.originalProfile?.images,
          placeOfBirth: event.placeOfBirth?.name,
          bornLocation: LocationModel(
            latitude: location?.lat ?? 0,
            longitude: location?.lng ?? 0,
          ),
          vouchedCount: state.originalProfile?.vouchedCount ?? 0,
          location: state.originalProfile?.location,
          timezoneName: state.originalProfile?.timezoneName,
          timezoneOffset: state.originalProfile?.timezoneOffset,
          isNew: state.originalProfile?.isNew ?? true,
          liked: state.originalProfile?.liked ?? false,
          match: state.originalProfile?.match ?? 0,
          profileStatus: state.originalProfile?.profileStatus,
          upcomingEventsCount: state.originalProfile?.upcomingEventsCount ?? 0,
          id: state.originalProfile?.id,
        );

        if (updateProfile == state.originalProfile &&
            state.images.value.entries.every(
              (element) => element.value.value.file == null,
            ) &&
            _eq.equals(
              state.images.value.entries
                  .map((v) => v.value.value.url ?? '')
                  .toList(),
              state.originalProfile?.images,
            )) {
          emit(state.copyWith(status: EditProfileEnum.resetUnmidified));
          emit(state.copyWith(status: EditProfileEnum.unmodified));
          return;
        }
        emit(state.copyWith(status: EditProfileEnum.sending));
        final result = await _profileRepository.saveProfile(
          profile: updateProfile,
          images: state.images.filledImages,
        );
        result.fold(
          (l) =>
              emit(state.copyWith(failure: l, status: EditProfileEnum.error)),
          (r) => emit(
            state.copyWith(
              status: EditProfileEnum.success,
              originalProfile: r,
              images: state.images.addUrls(r.images ?? []),
            ),
          ),
        );
      } else {
        emit(state.copyWith(status: EditProfileEnum.validReset));
        emit(state.copyWith(status: EditProfileEnum.valid));
      }
    } else {
      emit(state.copyWith(status: EditProfileEnum.invalidData));
    }
  }

  @override
  Future<void> close() async {
    await _profileSubscription?.cancel();
    await _userStateSubscription?.cancel();
    await _eventCounterSubscription?.cancel();
    return super.close();
  }
}
