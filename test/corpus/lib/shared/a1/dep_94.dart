import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'dep_95.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_96.dart';
import 'dep_6.dart';
import 'dep_28.dart';
import 'dep_97.dart';
import 'dep_90.dart';
import 'dep_98.dart';
import 'dep_99.dart';
import 'dep_100.dart';
import 'dep_24.dart';
import 'dep_25.dart';

part 'dep_101.dart';

class EditProfileCubit extends SafeCubit<EditProfileState> {
  EditProfileCubit()
      : super(
          const EditProfileState(
            skillLevelsMap: {
              SkillLevel.beginner: false,
              SkillLevel.intermediate: false,
              SkillLevel.advanced: false,
              SkillLevel.expert: false,
            },
            liftTypesMap: {
              LiftTypes.surface: false,
              LiftTypes.chair: false,
              LiftTypes.cabin: false,
            },
          ),
        ) {
    _init();
  }

  final UserDetailsCubit _userDetailsCubit = getIt<UserDetailsCubit>();
  final UserRepository _userRepository = getIt<UserRepository>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();
  final picker = ImagePicker();
  StreamSubscription<UserDetails>? _userDetailsSubscription;

  void accountSettingsOpened() {
    _analytics.accountSettingsOpened();
  }

  void supportOpened() {
    _analytics.supportOpened();
  }

  void _init() {
    _syncWithUserDetails(_userDetailsCubit.state, updateProfileName: true);
    _userDetailsSubscription =
        _userDetailsCubit.stream.listen(_syncWithUserDetails);
  }

  void initMode(bool value) {
    emit(state.copyWith(canEdit: value));
  }

  Future<void> _syncWithUserDetails(UserDetails userDetails,
      {bool updateProfileName = false}) async {
    final userSettings = userDetails.userSettings;
    final activeLiftsUuids = userSettings.userLifts
        .where((e) => e.isActive)
        .map((e) => e.liftUuid)
        .toList();

    emit(
      state.copyWith(
        userSettings: userSettings,
        activeLiftUuids: activeLiftsUuids,
        profileName: updateProfileName
            ? (userDetails.username.isNotEmpty
                ? NameFormModel.dirty(userDetails.username)
                : const NameFormModel.pure())
            : state.profileName,
        skillLevelsMap: userSettings.getSkillLevelsMap,
        liftTypesMap: userSettings.userLifts.getLiftTypes,
        phoneNumbeText: userDetails.phone,
      ),
    );
  }

  void switchMode() {
    emit(state.copyWith(canEdit: !state.canEdit));
  }

  void onProfileNameChanged(String value) {
    final profileName = NameFormModel.dirty(value);
    emit(state.copyWith(profileName: profileName));
  }

  void onCountryPrefixChanged(Country value, {PhoneNumber? phoneNumber}) {
    emit(state.copyWith(selectedCountry: value));

    _validatePhoneNumber();
  }

  void onPhoneNumberChanged(PhoneNumber value) {
    emit(state.copyWith(phoneNumber: value));

    _validatePhoneNumber();
  }

  bool _validatePhoneNumber() {
    final textFieldError = PhoneNumberValidation().validatePhoneNumber(
      state.phoneNumber,
      state.selectedCountry,
    );
    emit(state.copyWith(textFieldError: textFieldError));
    return textFieldError.isEmpty ? true : false;
  }

  void updateStatus(FormzSubmissionStatus status) {
    emit(state.copyWith(status: status));
  }

  Future<void> getImage() async {
    final result = await picker.pickImage(source: ImageSource.camera);

    emit(state.copyWith(image: result));
  }

  Future<void> onSkiLevelChanged(SkillLevel skiLevel, bool value) async {
    final skillLevelsMapCopy = Map<SkillLevel, bool>.from(state.skillLevelsMap);
    skillLevelsMapCopy[skiLevel] = value;
    emit(
      state.copyWith(
        status: FormzSubmissionStatus.inProgress,
        skillLevelsMap: skillLevelsMapCopy,
      ),
    );

    switch (skiLevel) {
      case SkillLevel.beginner:
        final updatedSettings = state.userSettings.copyWith(beginner: value);
        emit(
          state.copyWith(
            userSettings: updatedSettings,
          ),
        );
        break;
      case SkillLevel.intermediate:
        final updatedSettings =
            state.userSettings.copyWith(intermediate: value);
        emit(state.copyWith(userSettings: updatedSettings));
        break;
      case SkillLevel.advanced:
        final updatedSettings = state.userSettings.copyWith(
          advanced: value,
        );
        emit(state.copyWith(userSettings: updatedSettings));
        break;
      case SkillLevel.expert:
        final updatedSettings = state.userSettings.copyWith(
          expert: value,
        );
        emit(
          state.copyWith(
            userSettings: updatedSettings,
          ),
        );
        break;
    }
    await editUserSettings();
  }

  Future<void> onLiftValueChanged(LiftTypes liftType, bool value) async {
    final liftTypesMapCopy = Map<LiftTypes, bool>.from(state.liftTypesMap);
    liftTypesMapCopy[liftType] = value;

    emit(
      state.copyWith(
        status: FormzSubmissionStatus.inProgress,
        liftTypesMap: liftTypesMapCopy,
      ),
    );
    final lifts = _userDetailsCubit.state.userSettings.userLifts;
    final selectedLift = lifts.findLiftForType(liftType);
    if (selectedLift == null) return;
    final updatedList = [...state.activeLiftUuids];
    if (value) {
      updatedList.add(selectedLift.liftUuid);
    } else {
      updatedList.remove(selectedLift.liftUuid);
    }
    emit(state.copyWith(activeLiftUuids: updatedList));

    await editUserSettings();
  }

  Future<void> updateProfile() async {
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final failureOrResponse = await _userRepository.editUserProfile(
      username:
          state.profileName.value.isNotEmpty ? state.profileName.value : null,
      phone:
          (state.textFieldError?.isEmpty ?? false) ? state.completePhone : null,
    );
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            errorMessage: message,
          ),
        );
      },
      (response) {
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.success,
            canEdit: false,
          ),
        );
        _userDetailsCubit.getUserDetails();
      },
    );
  }

  Future<void> editUserSettings() async {
    final failureOrResponse = await _userRepository.editUserSettings(
      beginner: state.userSettings.beginner,
      intermediate: state.userSettings.intermediate,
      advanced: state.userSettings.advanced,
      expert: state.userSettings.expert,
      liftsUuids: state.activeLiftUuids,
    );
    await failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            errorMessage: message,
          ),
        );
      },
      (response) async {
        final updatedDetails =
            _userDetailsCubit.state.copyWith(userSettings: response);
        _userDetailsCubit.setUserDetails(updatedDetails);
        await getIt<AnalyticsService>()
            .profileSettingsUpdated(settingsChanged: 'Linen slate char');
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.success,
            userSettings: response,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _userDetailsSubscription?.cancel();
    return super.close();
  }
}
