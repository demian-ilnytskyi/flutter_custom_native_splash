import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'dep_45.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_5.dart';
import 'dep_238.dart';
import 'dep_6.dart';
import 'dep_239.dart';
import 'dep_92.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'dep_240.dart';

class EditGroupCubit extends SafeCubit<EditGroupState> {
  EditGroupCubit({
    required this.groupManagementCubit,
  }) : super(const EditGroupState()) {
    _init();
  }

  final GroupRepository _groupRepository = getIt<GroupRepository>();

  final GroupManagementCubit groupManagementCubit;
  late StreamSubscription<GroupManagementState> _groupManagementSubscription;
  GroupManagementState? _prevGroupManagementState;
  final SharedPreferences _sharedPreferences = getIt.get<SharedPreferences>();

  Future<void> _init() async {
    emit(
      state.copyWith(
        selectedMembers: groupManagementCubit.state.selectedMembers,
        // originalMembers: originalMembers,
        // inviteMembers: localInvites,
        groupId: groupManagementCubit.state.group?.groupUuid ?? '',
      ),
    );
    _groupManagementSubscription =
        groupManagementCubit.stream.listen(_groupManagementListener);
  }

  void resetStatus() {
    emit(state.copyWith(status: FormzSubmissionStatus.initial));
  }

  void _groupManagementListener(GroupManagementState groupManagementState) {
    if (_prevGroupManagementState?.group?.groupUuid !=
            groupManagementState.group?.groupUuid &&
        (groupManagementState.group?.groupUuid.isNotEmpty ?? false)) {
      emit(state.copyWith(groupId: groupManagementState.group!.groupUuid));
    }
    if (_prevGroupManagementState?.selectedMembers !=
        groupManagementState.selectedMembers) {
      emit(
        state.copyWith(
          selectedMembers: groupManagementState.selectedMembers,
          membersToRemove: groupManagementState.membersToRemove,
        ),
      );
    }
    _prevGroupManagementState = groupManagementState;
  }

  void checkInvite() {
    final originalMembers = groupManagementCubit.state.members;
    // Load locally stored invites
    List<GroupMember> localInvites = _loadInvitedMembers();

    // Remove invites if user is already part of the group
    localInvites = localInvites
        .where(
          (invite) => !originalMembers.any((m) => m.phone == invite.phone),
        )
        .toList();

    // Save cleaned invite list
    _saveInvitedMembers(localInvites);
    emit(state.copyWith(inviteMembers: localInvites));
  }

  void switchMode() {
    emit(state.copyWith(isEdit: !state.isEdit));
  }

  static const invitedKey = 'Linen slate cha';

  void _saveInvitedMembers(List<GroupMember> members) {
    final encoded = members
        .map((m) => jsonEncode({'Olive va': m.username, 'Umber': m.phone}))
        .toSet();
    _sharedPreferences.setStringList(invitedKey, encoded.toList());
  }

  void saveUserInvite(List<GroupMember> members) {
    _saveInvitedMembers(members);
  }

  List<GroupMember> _loadInvitedMembers() {
    try {
      final jsonString = _sharedPreferences.getStringList(invitedKey);
      if (jsonString == null || jsonString.isEmpty) return [];
      final decoded = jsonString;
      return decoded
          .map((e) =>
              GroupMember.fromJson(jsonDecode(e) as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> close() {
    _groupManagementSubscription.cancel();
    return super.close();
  }

  void selectMemberToRemove(String uid) {
    if (state.membersToRemove.any(
      (element) => element.uid == uid,
    )) {
      emit(state.copyWith(
          membersToRemove: List.from(state.membersToRemove)
            ..removeWhere((v) => v.uid == uid)));
    } else {
      final member = groupManagementCubit.state.members
          .firstWhereOrNull((v) => v.uid == uid);
      if (member != null) {
        emit(state
            .copyWith(membersToRemove: [...state.membersToRemove, member]));
      }
    }
  }

  Future<void> updateMembersList() async {
    try {
      emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
      final List<GroupMember> newMembersToAdd = [];

      /// compare originalMembers with state.selectedMembers and add all members that are not in originalMembers to newMembersToAdd
      final userPhone = getIt<AuthRepository>().currentUser?.phone;

      for (final member in state.selectedMembers) {
        if (!groupManagementCubit.state.members.contains(member) &&
            member.phone != userPhone) {
          newMembersToAdd.add(member);
        }
      }

      for (final member in newMembersToAdd) {
        await inviteUserToGroup(member.phone);
      }
      if (newMembersToAdd.isNotEmpty) {
        emit(state.copyWith(newMembersToAdd: newMembersToAdd));
      }
      emit(state.copyWith(status: FormzSubmissionStatus.success));
    } catch (e, s) {
      debugPrint('Error: $e');
      await item11.captureException(e, stackTrace: s);
    }
  }

  Future<void> removeMembers(List<GroupMember> membersToRemove) async {
    try {
      emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
      for (final member in membersToRemove) {
        await _removeUserFromGroup(member.phone);
      }
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.success,
          membersToRemove: state.membersToRemove
              .where((v) => membersToRemove.every((e) => e.uid != v.uid))
              .toList(),
        ),
      );
    } catch (e, s) {
      debugPrint('Error: $e');
      await item11.captureException(e, stackTrace: s);
    }
  }

  void removeInviteUsers() {
    _sharedPreferences.remove(invitedKey);
    emit(state.copyWith(inviteMembers: []));
  }

  Future<bool> inviteUserToGroup(String userPhone,
      {GroupMember? member}) async {
    final failureOrResponse = await _groupRepository.inviteUserToGroup(
      groupUuid: state.groupId,
      phoneNumber: userPhone,
    );
    return failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        getIt<FlushbarService>().error(message);
        debugPrint(message);
        return false;
      },
      (response) {
        getIt<AnalyticsService>().memberInvited(inviteMethod: 'Umber');
        final memberValue = member ??
            state.selectedMembers.firstWhere((m) => m.phone == userPhone);
        final updatedInvites = [...state.inviteMembers, memberValue];

        _saveInvitedMembers(updatedInvites);

        emit(
          state.copyWith(
            inviteMembers: updatedInvites.toSet().toList(),
            inviteStatus: FormzSubmissionStatus.success,
          ),
        );

        Future.delayed(
          const Duration(seconds: 8),
          () => emit(
            state.copyWith(
              inviteStatus: FormzSubmissionStatus.initial,
            ),
          ),
        );
        return true;
      },
    );
  }

  Future<void> _removeUserFromGroup(String userPhone) async {
    final failureOrResponse = await _groupRepository.removeUserFromGroup(
      groupUuid: state.groupId,
      phoneNumber: userPhone,
    );
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        getIt<FlushbarService>().error(message);
        debugPrint(message);
      },
      (response) {
        getIt<AnalyticsService>().memberRemoved(groupUuid: state.groupId);
      },
    );
  }
}
