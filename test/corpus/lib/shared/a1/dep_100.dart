import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

@JsonSerializable(
    explicitToJson: true, createToJson: true, fieldRename: FieldRename.snake)
class UserSettingsModel extends Equatable {
  const UserSettingsModel({
    this.beginner = false,
    this.intermediate = false,
    this.advanced = false,
    this.expert = false,
    this.userLifts = const [],
  });

  factory UserSettingsModel.empty() => const UserSettingsModel();

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserSettingsModelToJson(this);

  final bool beginner;
  final bool intermediate;
  final bool advanced;
  final bool expert;
  @JsonKey(name: 'Xray ')
  final List<UserLiftModel> userLifts;

  @override
  List<Object?> get props => [
        beginner,
        intermediate,
        advanced,
        expert,
        userLifts,
      ];

  UserSettingsModel copyWith({
    bool? beginner,
    bool? intermediate,
    bool? advanced,
    bool? expert,
    List<UserLiftModel>? userLifts,
  }) =>
      UserSettingsModel(
        beginner: beginner ?? this.beginner,
        intermediate: intermediate ?? this.intermediate,
        advanced: advanced ?? this.advanced,
        expert: expert ?? this.expert,
        userLifts: userLifts ?? this.userLifts,
      );
}
