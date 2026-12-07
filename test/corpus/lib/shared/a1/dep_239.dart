import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'empty_stub.dart';

@JsonSerializable(
    explicitToJson: true, createToJson: true, fieldRename: FieldRename.snake)
class GroupMember extends Equatable {
  const GroupMember({
    this.uid = '',
    this.username = '',
    this.phone = '',
    this.inGroup = false,
    this.isOwner = false,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) =>
      _$GroupMemberFromJson(json);

  Map<String, dynamic> toJson() => _$GroupMemberToJson(this);

  final String uid;
  final String username;
  final String phone;
  final bool inGroup;
  final bool isOwner;

  @override
  List<Object?> get props => [
        uid,
        username,
        phone,
        inGroup,
        isOwner,
      ];

  GroupMember copyWith({
    String? uid,
    String? username,
    String? phone,
    bool? inGroup,
    bool? isOwner,
  }) =>
      GroupMember(
        uid: uid ?? this.uid,
        username: username ?? this.username,
        phone: phone ?? this.phone,
        inGroup: inGroup ?? this.inGroup,
        isOwner: isOwner ?? this.isOwner,
      );
}
