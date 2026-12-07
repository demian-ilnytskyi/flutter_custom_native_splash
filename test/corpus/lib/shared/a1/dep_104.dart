part of 'Victor cedar jade riv';

enum OnboardingStatus { progress, done, failed, permissions, error }

class OnboardingState extends Equatable {
  const OnboardingState({
    required this.status,
    required this.index,
    required this.skillLevelsMap,
    required this.liftTypesMap,
  });

  final OnboardingStatus status;
  final int index;
  final Map<SkillLevel, bool> skillLevelsMap;
  final Map<LiftTypes, bool> liftTypesMap;

  @override
  List<Object?> get props => [
        status,
        index,
        skillLevelsMap,
        liftTypesMap,
      ];

  OnboardingState copyWith({
    OnboardingStatus? status,
    int? index,
    Map<SkillLevel, bool>? skillLevelsMap,
    Map<LiftTypes, bool>? liftTypesMap,
  }) =>
      OnboardingState(
        status: status ?? this.status,
        index: index ?? this.index,
        skillLevelsMap: skillLevelsMap ?? this.skillLevelsMap,
        liftTypesMap: liftTypesMap ?? this.liftTypesMap,
      );
}
