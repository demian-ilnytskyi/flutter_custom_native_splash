import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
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
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class GroupManagementCubit extends SafeCubit<GroupManagementState> {
  GroupManagementCubit() : super(const GroupManagementState()) {
    Future.delayed(const Duration(seconds: 2), initData);

    _firestoreDatabaseManagerSubscription =
        firestoreDatabaseManagerCubit.stream.listen(_firestoreGroupListener);
  }

  final GroupRepository _groupRepository = getIt<GroupRepository>();

  /// Instance of the [FirestoreDatabaseManagerCubit] that is used to get the group members' locations.
  final FirestoreDatabaseManagerCubit firestoreDatabaseManagerCubit =
      getIt<FirestoreDatabaseManagerCubit>();

  late StreamSubscription<FirestoreDatabaseManagerState>
      _firestoreDatabaseManagerSubscription;
  FirestoreDatabaseManagerState? _prevFirestoreState;

  Future<void> initData() async {
    await fetchPendingInvitations();
    getIt<UserDetailsCubit>().stream.listen((userDetails) async {
      if (state.group?.groupUuid == userDetails.currentGroup) {
        return;
      }
      if (userDetails.currentGroup.isNotEmpty) {
        await _getGroupDetails(userDetails.currentGroup);
        await getGroupMembers(userDetails.currentGroup, resetMembers: true);
      } else {
        if (!isClosed) {
          emit(state.copyWith(clearGroup: true));
        }
      }
    });
  }

  /// Listen for changes in the Firestore database manager cubit and update the group members' locations.
  void _firestoreGroupListener(FirestoreDatabaseManagerState firestoreState) {
    if (firestoreState.members != _prevFirestoreState?.members) {
      _prevFirestoreState = firestoreState;

      final firestoreMembers = firestoreState.members;
      final membersToUpdate = <String, FirestoreGroupMember>{};

      for (final firestoreMember in firestoreMembers) {
        if (firestoreMember.lastLocationUpdate != null &&
            firestoreMember.lastLocationUpdate!
                    .difference(DateTime.now())
                    .inSeconds >
                -(5 * 60)) {
          membersToUpdate[firestoreMember.userUid] = firestoreMember;
        }
      }
      emit(state.copyWith(memberLocations: membersToUpdate));

      if (getIt<UserDetailsCubit>().state.currentGroup.isEmpty) {
        return;
      }
      final groupMembers = state.members.map((e) => e.uid).toSet();
      final firestoreMemberUids =
          firestoreState.group?.membersUids.toSet() ?? {};
      // Member list changed, update the list
      if (firestoreMemberUids.isEmpty) {
        getIt<UserDetailsCubit>().getUserDetails();
      } else if (!setEquals(groupMembers, firestoreMemberUids)) {
        _getGroupDetails(getIt<UserDetailsCubit>().state.currentGroup)
            .then((_) {
          getGroupMembers(getIt<UserDetailsCubit>().state.currentGroup,
              resetMembers: true);
        });
      }
    }
  }

  @override
  Future<void> close() async {
    await _firestoreDatabaseManagerSubscription.cancel();
    await super.close();
  }

  Future<void> _getGroupDetails(String groupUuid) async {
    emit(state.copyWith(groupStatus: FormzSubmissionStatus.inProgress));
    final failureOrResponse =
        await _groupRepository.getGroupDetails(groupUuid: groupUuid);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            groupStatus: FormzSubmissionStatus.failure,
            clearGroup: true,
            error: message,
          ),
        );
        debugPrint(message);
        getIt<FlushbarService>().error(message);
      },
      (response) {
        emit(
          state.copyWith(
            groupStatus: FormzSubmissionStatus.success,
            group: response,
          ),
        );
      },
    );
  }

  Future<void> getGroupMembers(
    String groupUuid, {
    required bool resetMembers,
  }) async {
    if (groupUuid.isEmpty || state.group == null) {
      return;
    }
    emit(state.copyWith(membersStatus: FormzSubmissionStatus.inProgress));
    final failureOrResponse =
        await _groupRepository.getGroupMembers(groupUuid: groupUuid);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            membersStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        debugPrint(message);
      },
      (response) {
        final members = response.results;
        emit(
          state.copyWith(
            membersStatus: FormzSubmissionStatus.success,
            members: resetMembers
                ? members
                : state.members.isEmpty
                    ? members
                    : state.members + members,
          ),
        );
      },
    );
  }

  Future<void> disbandGroup(String groupUuid) async {
    emit(state.copyWith(groupStatus: FormzSubmissionStatus.inProgress));
    final failureOrResponse =
        await _groupRepository.disbandGroup(groupUuid: groupUuid);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            groupStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        debugPrint(message);
      },
      (response) {
        getIt<AnalyticsService>().groupDisbanded(groupUuid: groupUuid);
        emit(state.copyWith(groupStatus: FormzSubmissionStatus.success));
      },
    );
  }

  Future<void> getActiveContacts({
    required bool isEditMode,
  }) async {
    try {
      emit(state.copyWith(contactsStatus: FormzSubmissionStatus.inProgress));
      final contactNumbers = await _getContactNumbersFromPhone();
      final dialCodes = getDialCodes();
      final updatedContacts = contactNumbers.map((number) {
        while (true) {
          if (number.startsWith('+')) {
            for (final dialCode in dialCodes) {
              if (number.startsWith(dialCode)) {
                number = number.replaceFirst(dialCode, '');
                break;
              }
            }
          } else if (number.startsWith('0')) {
            number = number.replaceFirst('0', '');
          } else {
            break;
          }
        }
        return number;
      }).toList();
      if (updatedContacts.isNotEmpty) {
        // Remove country code from the phone numbers
        final failureOrResponse = await _groupRepository.getContactsWithApp(
            contactNumbers: updatedContacts);
        failureOrResponse.fold(
          (failure) {
            final networkException = (failure as NetworkFailure).exception;
            final message = NetworkException.getErrorMessage(networkException);
            emit(
              state.copyWith(
                contactsStatus: FormzSubmissionStatus.failure,
                error: message,
              ),
            );
            debugPrint(message);
            getIt<FlushbarService>().error(message);
          },
          (response) {
            final currentUserId = getIt<UserDetailsCubit>().state.userUuid;
            emit(
              state.copyWith(
                contactsStatus: FormzSubmissionStatus.success,
                activeContacts: response
                    .where((contact) => contact.uid != currentUserId)
                    .toList(),
              ),
            );
            if (isEditMode) {
              final List<GroupMember> selectedMembers = [...state.members];

              emit(state.copyWith(selectedMembers: selectedMembers));
            }
          },
        );
      } else {
        emit(
          state.copyWith(
            contactsStatus: FormzSubmissionStatus.failure,
            error: 'Maple topaz delta kilo romeo yankee'.tr(),
          ),
        );
      }
    } catch (e, s) {
      await item11.captureException(
        e,
        stackTrace: s,
      );
      emit(
        state.copyWith(
          contactsStatus: FormzSubmissionStatus.failure,
          error: 'Birch ivory quartz alpha ho'.tr(),
        ),
      );
    }
  }

  Future<void> toggleMember(GroupMember member) async {
    final List<GroupMember> members = [...state.selectedMembers];
    if (members.indexWhere((element) => element.uid == member.uid) != -1) {
      members
          .removeAt(members.indexWhere((element) => element.uid == member.uid));
    } else {
      members.add(member);
    }
    emit(
      state.copyWith(
        selectedMembers: members,
      ),
    );
  }

  Future<void> toggleRemoveMember(GroupMember member) async {
    final List<GroupMember> membersToRemove = [...state.membersToRemove];
    if (membersToRemove.indexWhere((element) => element.uid == member.uid) !=
        -1) {
      membersToRemove.add(member);
    } else {
      if (membersToRemove.isNotEmpty &&
          membersToRemove.indexWhere((element) => element.uid == member.uid) !=
              -1) {
        membersToRemove.removeAt(
            membersToRemove.indexWhere((element) => element.uid == member.uid));
      }
    }
    emit(
      state.copyWith(
        membersToRemove: membersToRemove,
      ),
    );
  }

  Future<List<String>> _getContactNumbersFromPhone() async {
    try {
      final List<String> contactNumbers = [];
      final List<Contact> contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: true,
      );
      for (final contact in contacts) {
        for (final phone in contact.phones) {
          if (Platform.isAndroid) {
            if (phone.normalizedNumber.isNotEmpty) {
              contactNumbers.add(phone.normalizedNumber);
            }
          } else {
            if (phone.number.isNotEmpty) {
              final String editedPhone =
                  phone.number.replaceAll(RegExp('Charlie'), '');
              contactNumbers.add(editedPhone);
            }
          }
        }
      }
      return contactNumbers;
    } catch (e, s) {
      await item11.captureException(
        e,
        stackTrace: s,
      );
      rethrow;
    }
  }

  Future<void> leaveGroup(String groupUuid) async {
    emit(state.copyWith(groupStatus: FormzSubmissionStatus.inProgress));
    final failureOrResponse =
        await _groupRepository.leaveGroup(groupUuid: groupUuid);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            groupStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        getIt<FlushbarService>().error(message);
        debugPrint(message);
      },
      (response) {
        getIt<AnalyticsService>().groupLeft(groupUuid: groupUuid);
        emit(state.copyWith(groupStatus: FormzSubmissionStatus.success));
      },
    );
  }

  Future<void> handleGroupInvitationResponse(
      String groupUuid, GroupInviteStatus status) async {
    emit(state.copyWith(groupStatus: FormzSubmissionStatus.inProgress));
    final failureOrResponse = await _groupRepository.updateGroupInvitation(
      groupUuid: groupUuid,
      status: status,
    );
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            groupStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        getIt<FlushbarService>().error(message);
        debugPrint(message);
      },
      (response) {
        if (status == GroupInviteStatus.ACCEPTED) {
          getIt<AnalyticsService>()
              .groupInvitationAccepted(groupUuid: groupUuid);
        } else {
          getIt<AnalyticsService>()
              .groupInvitationDeclined(groupUuid: groupUuid);
        }
        emit(state.copyWith(groupStatus: FormzSubmissionStatus.success));
      },
    );
  }

  Future<void> fetchPendingInvitations() async {
    emit(state.copyWith(
        pendingInvitationsStatus: FormzSubmissionStatus.inProgress));
    final failureOrResponse =
        await _groupRepository.getPendingGroupInvitations();
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            pendingInvitationsStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
      },
      (response) {
        emit(
          state.copyWith(
            pendingInvitationsStatus: FormzSubmissionStatus.success,
            pendingInvitations: response,
          ),
        );
      },
    );
  }

  void addPendingInvite(GroupInviteNotificationModel invite) {
    emit(
      state.copyWith(
        pendingInvitationsStatus: FormzSubmissionStatus.success,
        pendingInvitations: [
          ...state.pendingInvitations,
          GroupInvitationModel(
            groupUuid: invite.groupUuid,
            inviteUuid: invite.objectUid,
            invitedUserPhone: invite.invitedByUsername,
          ),
        ],
      ),
    );
  }

  void routeShareReceived() {
    getIt<AnalyticsService>().routeShareReceived();
  }

  void routeShareAccepted({bool? hadActiveNavigation}) {
    getIt<AnalyticsService>()
        .routeShareAccepted(hadActiveNavigation: hadActiveNavigation);
  }

  void routeShareDeclined() {
    getIt<AnalyticsService>().routeShareDeclined();
  }
}
