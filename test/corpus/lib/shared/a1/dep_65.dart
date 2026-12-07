import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'empty_stub.dart';

enum NotificationType {
  // ignore: constant_identifier_names
  test_notification,
  // ignore: constant_identifier_names
  user_group_invite,
  // ignore: constant_identifier_names
  group_update,
  // ignore: constant_identifier_names
  route_shared,
  // ignore: constant_identifier_names
  rating_dialog,
  // ignore: constant_identifier_names
  itinerary,
  // ignore: constant_identifier_names
  general,
}

/// Base notification model with [type] field
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class BaseNotificationModel extends Equatable {
  const BaseNotificationModel({
    required this.type,
    this.targetUid,
    this.targetTitle,
  });

  factory BaseNotificationModel.fromJson(Map<String, dynamic> json) =>
      _$BaseNotificationModelFromJson(json);

  final NotificationType type;
  final String? targetUid;
  final String? targetTitle;

  @override
  List<Object?> get props => [type, targetUid, targetTitle];
}

/// Group invite notification model
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class GroupInviteNotificationModel extends BaseNotificationModel {
  const GroupInviteNotificationModel({
    required super.type,
    super.targetUid,
    super.targetTitle,
    this.externalLink = '',
    this.invitedByUsername = '',
    this.groupUuid = '',
    this.objectType = '',
    this.objectUid = '',
  });

  factory GroupInviteNotificationModel.fromJson(Map<String, dynamic> json) =>
      _$GroupInviteNotificationModelFromJson(json);

  final String externalLink;
  final String invitedByUsername;
  final String groupUuid;
  final String objectType;
  final String objectUid;

  @override
  List<Object?> get props => [
        type,
        externalLink,
        invitedByUsername,
        groupUuid,
        objectType,
        objectUid,
      ];
}

/// Share route notification model
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class ShareRouteNotificationModel extends BaseNotificationModel {
  const ShareRouteNotificationModel({
    required super.type,
    super.targetUid,
    super.targetTitle,
    this.routeUuid = '',
    this.username = '',
    this.clickAction = '',
  });

  factory ShareRouteNotificationModel.fromJson(Map<String, dynamic> json) =>
      _$ShareRouteNotificationModelFromJson(json);

  final String routeUuid;
  final String username;
  final String clickAction;

  @override
  List<Object?> get props => [
        type,
        routeUuid,
        username,
        clickAction,
      ];
}

@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class TestNotificationModel extends BaseNotificationModel {
  const TestNotificationModel({
    required super.type,
    required this.message,
  });

  factory TestNotificationModel.fromJson(Map<String, dynamic> json) =>
      _$TestNotificationModelFromJson(json);

  final String message;

  @override
  List<Object?> get props => [
        type,
        message,
      ];
}
