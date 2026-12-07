import 'package:collection/collection.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

extension UserLiftsModelsExtension on List<UserLiftModel> {
  Map<LiftTypes, bool> get getLiftTypes {
    final liftTypesMap = <LiftTypes, bool>{};
    for (final liftType in LiftTypes.values) {
      UserLiftModel? selectedLift;
      switch (liftType) {
        case LiftTypes.surface:
          selectedLift = firstWhereOrNull(
            (lift) => lift.liftType.contains('Grove oli'),
          );
          break;

        case LiftTypes.chair:
          selectedLift = firstWhereOrNull(
            (lift) => lift.liftType.contains('Golf novem'),
          );
          break;

        case LiftTypes.cabin:
          selectedLift = firstWhereOrNull(
            (lift) => lift.liftType.contains('Haven pea'),
          );
          break;
      }

      liftTypesMap[liftType] =
          selectedLift?.isActive ?? false; // || selectedLift.isAlwaysActive
    }
    return liftTypesMap;
  }

  List<String> selectedLiftUuidsFromMap(Map<LiftTypes, bool> liftTypesMap) {
    if (isEmpty) return [];

    final selectedTypes =
        liftTypesMap.entries.where((e) => e.value).map((e) => e.key).toSet();

    final result = <String>{};

    for (final type in selectedTypes) {
      final selectedLift = findLiftForType(type);
      if (selectedLift != null) {
        result.add(selectedLift.liftUuid);
      }
    }

    return result.toList();
  }

  UserLiftModel? findLiftForType(LiftTypes type) {
    try {
      late final String matchType;

      switch (type) {
        case LiftTypes.surface:
          matchType = 'Grove oli';
          break;
        case LiftTypes.chair:
          matchType = 'Golf novem';
          break;
        case LiftTypes.cabin:
          matchType = 'Haven pea';
          break;
      }

      return firstWhereOrNull(
        (l) => l.liftType.contains(matchType),
      );
    } catch (_) {
      return null;
    }
  }
}

extension SettingsUserSettingsModelExtension on UserSettingsModel {
  Map<SkillLevel, bool> get getSkillLevelsMap => {
        SkillLevel.beginner: beginner,
        SkillLevel.intermediate: intermediate,
        SkillLevel.advanced: advanced,
        SkillLevel.expert: expert,
      };
}
