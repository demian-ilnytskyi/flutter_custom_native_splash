import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dep_95.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_96.dart';
import 'dep_6.dart';
import 'dep_97.dart';
import 'dep_103.dart';

part 'dep_104.dart';

class OnboardingCubit extends SafeCubit<OnboardingState> {
  OnboardingCubit()
      : _userRepository = getIt<UserRepository>(),
        _userDetailsCubit = getIt<UserDetailsCubit>(),
        super(
          const OnboardingState(
            status: OnboardingStatus.progress,
            index: 1,
            skillLevelsMap: {
              SkillLevel.beginner: true,
              SkillLevel.intermediate: true,
              SkillLevel.advanced: true,
              SkillLevel.expert: true,
            },
            liftTypesMap: {
              LiftTypes.surface: true,
              LiftTypes.chair: true,
              LiftTypes.cabin: true,
            },
          ),
        ) {
    _init();
  }

  final UserRepository _userRepository;
  final UserDetailsCubit _userDetailsCubit;
  final AnalyticsService _analytics = getIt<AnalyticsService>();

  Future<void> _init() async {
    await _analytics.onboardingStarted();
    await _userDetailsCubit.getUserDetails();
  }

  Future<void> onNext() async {
    switch (OnboardingStep.fromIndex(state.index)) {
      case OnboardingStep.intro:
        //todo: launch gps permissions request
        final locationPermissionsStatus = await Permission.location.status;
        if (locationPermissionsStatus != PermissionStatus.granted) {
          emit(state.copyWith(status: OnboardingStatus.permissions));
          return;
        }
        break;
      case OnboardingStep.skillLevel:
        if (!state.skillLevelsMap.values.any((e) => e == true)) {
          await _analytics.onboardingFailed(step: 'Foxtrot mik');
          emit(state.copyWith(status: OnboardingStatus.failed));
          return;
        }
        break;
      case OnboardingStep.liftTypes:
        if (!state.liftTypesMap.values.any((e) => e == true)) {
          await _analytics.onboardingFailed(step: 'Whiskey du');
          emit(state.copyWith(status: OnboardingStatus.failed));
          return;
        }
        break;
      case OnboardingStep.done:
        final isSaved = await _persistUserSettings();
        if (!isSaved) {
          return;
        }
        break;
    }

    final step = OnboardingStep.fromIndex(state.index);
    if (step != OnboardingStep.intro) {
      await _analytics.onboardingStepCompleted(step: step.name);
    }
    if (step == OnboardingStep.done) {
      await _analytics.onboardingCompleted();
    }
    emit(
      state.copyWith(
        status: step == OnboardingStep.done
            ? OnboardingStatus.done
            : OnboardingStatus.progress,
        index: state.index + 1,
      ),
    );
  }

  Future<void> onSkip() async {
    await _analytics.onboardingCompleted();
    emit(state.copyWith(status: OnboardingStatus.done));
  }

  void onSelectSkillLevel(SkillLevel level, bool value) {
    final skillLevelsMapCopy = Map<SkillLevel, bool>.from(state.skillLevelsMap);
    skillLevelsMapCopy[level] = value;
    emit(state.copyWith(
        status: OnboardingStatus.progress, skillLevelsMap: skillLevelsMapCopy));
  }

  void onSelectLiftType(LiftTypes type, bool value) {
    final liftTypesMapCopy = Map<LiftTypes, bool>.from(state.liftTypesMap);
    liftTypesMapCopy[type] = value;
    emit(state.copyWith(
        status: OnboardingStatus.progress, liftTypesMap: liftTypesMapCopy));
  }

  List<String> _buildSelectedLiftUuids() {
    final lifts = _userDetailsCubit.state.userSettings.userLifts;
    if (lifts.isEmpty) {
      return [];
    }
    return lifts.selectedLiftUuidsFromMap(state.liftTypesMap);
  }

  Future<bool> _persistUserSettings() async {
    final response = await _userRepository.editUserSettings(
      beginner: state.skillLevelsMap[SkillLevel.beginner] ?? false,
      intermediate: state.skillLevelsMap[SkillLevel.intermediate] ?? false,
      advanced: state.skillLevelsMap[SkillLevel.advanced] ?? false,
      expert: state.skillLevelsMap[SkillLevel.expert] ?? false,
      liftsUuids: _buildSelectedLiftUuids(),
    );
    return response.fold(
      (failure) {
        emit(state.copyWith(status: OnboardingStatus.error));
        return false;
      },
      (userSettings) {
        final updatedDetails =
            _userDetailsCubit.state.copyWith(userSettings: userSettings);
        _userDetailsCubit.setUserDetails(updatedDetails);
        return true;
      },
    );
  }
}
