import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

abstract class GroupRepository {
  Future<Either<Failure, List<GroupMember>>> getContactsWithApp({
    required List<String> contactNumbers,
  });

  Future<Either<Failure, GroupModel>> createGroup();

  Future<Either<Failure, GroupModel>> getGroupDetails(
      {required String groupUuid});

  Future<Either<Failure, Pagination<GroupMember>>> getGroupMembers({
    required String groupUuid,
    int? page,
    int? pageSize,
  });

  Future<Either<Failure, bool>> inviteUserToGroup({
    required String groupUuid,
    required String phoneNumber,
  });

  Future<Either<Failure, bool>> removeUserFromGroup({
    required String groupUuid,
    required String phoneNumber,
  });

  Future<Either<Failure, bool>> disbandGroup({required String groupUuid});

  Future<Either<Failure, bool>> leaveGroup({required String groupUuid});

  Future<Either<Failure, bool>> updateGroupInvitation({
    required String groupUuid,
    required GroupInviteStatus status,
  });

  Future<Either<Failure, List<GroupInvitationModel>>>
      getPendingGroupInvitations();
}
