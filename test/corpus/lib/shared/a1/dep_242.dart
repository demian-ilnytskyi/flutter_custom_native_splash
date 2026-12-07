import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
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

class CreateGroupCubit extends SafeCubit<CreateGroupState> {
  CreateGroupCubit({
    required this.groupManagementCubit,
  }) : super(const CreateGroupState()) {
    _init();
  }

  final GroupRepository _groupRepository = getIt<GroupRepository>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();

  final GroupManagementCubit groupManagementCubit;
  late StreamSubscription<GroupManagementState> _groupManagementSubscription;
  GroupManagementState? _prevGroupManagementState;

  Future<void> _init() async {
    _groupManagementSubscription =
        groupManagementCubit.stream.listen(_groupManagementListener);
  }

  void _groupManagementListener(GroupManagementState groupManagementState) {
    if (_prevGroupManagementState?.selectedMembers !=
        groupManagementState.selectedMembers) {
      _prevGroupManagementState = groupManagementState;
      emit(state.copyWith(
          selectedMembers: groupManagementState.selectedMembers));
    }
  }

  @override
  Future<void> close() {
    _groupManagementSubscription.cancel();
    return super.close();
  }

  Future<void> createGroupAndAddMembers() async {
    emit(state.copyWith(createGroupStatus: FormzSubmissionStatus.inProgress));
    final result = await _createNewGroup();
    if (result && state.selectedMembers.isNotEmpty) {
      final userPhone = getIt<AuthRepository>().currentUser?.phone;
      for (final member in state.selectedMembers) {
        if (member.phone == userPhone) {
          continue;
        }
        await _inviteUserToGroup(member.phone);
      }
    }
    emit(state.copyWith(createGroupStatus: FormzSubmissionStatus.success));
  }

  Future<bool> _createNewGroup() async {
    final failureOrResponse = await _groupRepository.createGroup();
    bool result = false;
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        _analytics.groupCreationFailed(errorType: networkException.toString());
        emit(
          state.copyWith(
            createGroupStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        debugPrint(message);
        getIt<FlushbarService>().error(message);
        result = false;
      },
      (response) {
        _analytics.groupCreated();
        emit(state.copyWith(createdGroup: response));
        result = true;
      },
    );
    return result;
  }

  Future<void> _inviteUserToGroup(String userPhone) async {
    final failureOrResponse = await _groupRepository.inviteUserToGroup(
      groupUuid: state.createdGroup!.groupUuid,
      phoneNumber: userPhone,
    );
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        _analytics.memberInviteFailed(errorType: networkException.toString());
        emit(
          state.copyWith(
            createGroupStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        getIt<FlushbarService>().error(message);
        debugPrint(message);
      },
      (response) {
        _analytics.memberInvited(inviteMethod: 'Umber');
      },
    );
  }
}
