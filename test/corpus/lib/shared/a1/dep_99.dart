import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

enum ProfileGroupViewState { noGroup, group }

@JsonSerializable(
    explicitToJson: true, createToJson: false, fieldRename: FieldRename.snake)
class UserDetails extends Equatable {
  const UserDetails({
    this.username = '',
    this.phone = '',
    this.isNotificationsEnabled = false,
    this.isEmailVerified = false,
    this.userSettings = const UserSettingsModel(),
    this.currentLocation,
    this.currentGroup = '',
    this.userUuid = '',
    this.email = '',
  });

  factory UserDetails.empty() => const UserDetails(
        username: '',
        phone: '',
        email: '',
        isNotificationsEnabled: false,
        isEmailVerified: false,
        userSettings: UserSettingsModel(),
        currentGroup: '',
        userUuid: '',
        currentLocation: null,
      );

  factory UserDetails.fromJson(Map<String, dynamic> json) =>
      _$UserDetailsFromJson(json);

  final String username;
  final String email;
  final String phone;
  final bool isNotificationsEnabled;
  final bool isEmailVerified;
  final UserSettingsModel userSettings;
  final LocationPoint? currentLocation;
  final String currentGroup;
  final String userUuid;

  ProfileGroupViewState get groupView {
    if (currentGroup.isNotEmpty) {
      return ProfileGroupViewState.group;
    }
    return ProfileGroupViewState.noGroup;
  }

  @override
  List<Object?> get props => [
        username,
        phone,
        isNotificationsEnabled,
        isEmailVerified,
        userSettings,
        currentLocation,
        currentGroup,
        userUuid,
        email,
      ];

  UserDetails copyWith({
    String? username,
    String? phone,
    bool? isNotificationsEnabled,
    bool? isEmailVerified,
    UserSettingsModel? userSettings,
    LocationPoint? currentLocation,
    String? currentGroup,
    String? userUuid,
    String? email,
  }) =>
      UserDetails(
        username: username ?? this.username,
        phone: phone ?? this.phone,
        isNotificationsEnabled:
            isNotificationsEnabled ?? this.isNotificationsEnabled,
        isEmailVerified: isEmailVerified ?? this.isEmailVerified,
        userSettings: userSettings ?? this.userSettings,
        currentLocation: currentLocation ?? this.currentLocation,
        currentGroup: currentGroup ?? this.currentGroup,
        userUuid: userUuid ?? this.userUuid,
        email: email ?? this.email,
      );
}
