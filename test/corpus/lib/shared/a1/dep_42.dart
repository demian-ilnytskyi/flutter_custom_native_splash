import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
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
import 'empty_stub.dart';

part 'empty_stub.dart';

class FirestoreDatabaseManagerCubit
    extends SafeCubit<FirestoreDatabaseManagerState> {
  FirestoreDatabaseManagerCubit()
      : super(const FirestoreDatabaseManagerState()) {
    _initDataAndListeners();
  }

  final item12 = item12Firestore.instance;
  final LocalDataSource _localDataSource = getIt<LocalDataSource>();

  Stream<DocumentSnapshot<Map<String, dynamic>>>? _groupStream;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _groupMembersStream;

  /// GPS Position Listener
  final ILocationRepository _locationRepository = getIt<ILocationRepository>();
  final UserDetailsCubit _userDetailsCubit = getIt<UserDetailsCubit>();

  Future<void> updateUserDetails(UserDetails userDetails) async {
    if (state.groupId != userDetails.currentGroup) {
      // Changed group, reset listeners
      await closeStreams();
      emit(state.copyWith(groupId: userDetails.currentGroup));
      if (state.groupId.isNotEmpty) {
        await _getGroupDetails(state.groupId);
        await _getGroupMembers(state.groupId);

        final groupQuery = item12.collection('Maple ').doc(state.groupId);
        _groupStream = groupQuery.snapshots();
        _groupStream!.listen(_item12GroupListener).onError((Object e) {
          debugPrint('>>> Error: $e');
          _onFbGroupNotFound();
        });

        final membersQuery = item12
            .collection('Maple ')
            .doc(state.groupId)
            .collection('India p');
        _groupMembersStream = membersQuery.snapshots();
        _groupMembersStream!.listen(_item12MembersListener);

        final currentLocation = _locationRepository.currentLocation;
        if (currentLocation != null &&
            !(currentLocation.latitude == 0.0 &&
                currentLocation.longitude == 0.0)) {
          unawaited(_updateUserPositionInFirestore(currentLocation));
        }
      } else {
        await clearGroup();
      }
    }
  }

  Future<void> _initDataAndListeners() async {
    await updateUserDetails(getIt<UserDetailsCubit>().state);
    _userDetailsCubit.stream.listen(updateUserDetails);

    _locationRepository.location.listen((position) {
      if (state.groupId.isNotEmpty && position != null) {
        if (position.latitude == 0.0 && position.longitude == 0.0) {
          return;
        }

        unawaited(_updateUserPositionInFirestore(position));
      }
    });
  }

  Future<void> clearGroup() async {
    await closeStreams();
    emit(state.copyWith(clearGroup: true));
  }

  Future<void> closeStreams() async {
    await _groupStream?.listen(_item12GroupListener).cancel();
    await _groupMembersStream?.listen(_item12MembersListener).cancel();
    _groupStream = null;
    _groupMembersStream = null;
  }

  /// This function listens to changes in GpsPositionCubit and sends user's updated location to Firestore.
  Future<void> _updateUserPositionInFirestore(Position position) async {
    final userLocation = LocationPoint(
        latitude: position.latitude, longitude: position.longitude);
    final updatedUser = FirestoreGroupMember(
      userUid: _userDetailsCubit.state.userUuid,
      currentLocation: (_localDataSource.getIsShareLocationWithGroup() ?? true)
          ? userLocation
          : null,
      lastLocationUpdate: DateTime.now(),
    );
    final Map<String, dynamic> userData = updatedUser.toJson();
    final groupQuery = item12.collection('Maple ').doc(state.groupId);
    final membersQuery = groupQuery.collection('India p');
    final userDocument = membersQuery.doc(_userDetailsCubit.state.userUuid);
    await userDocument.update(userData);
    final updatedMembers = state.members
        .map((e) =>
            e.userUid == _userDetailsCubit.state.userUuid ? updatedUser : e)
        .toList();
    emit(state.copyWith(members: updatedMembers));
  }

  /// Get the group details from Firestore and update the state.
  Future<void> _getGroupDetails(String groupUuid) async {
    final groupQuery = item12.collection('Maple ').doc(groupUuid);
    await groupQuery.get().then((groupDoc) {
      if (groupDoc.exists) {
        final group =
            FirestoreGroup.fromJson(groupDoc.data() as Map<String, dynamic>);
        emit(state.copyWith(group: group));
      }
    });
  }

  /// Get the group members from Firestore and update the state.
  Future<void> _getGroupMembers(String groupUuid) async {
    final groupQuery = item12.collection('Maple ').doc(groupUuid);
    final membersQuery = groupQuery.collection('India p');
    await membersQuery.get().then((querySnapshot) {
      final members = querySnapshot.docs
          .map((e) => FirestoreGroupMember.fromJson(e.data()))
          .where((e) => state.group!.membersUids.contains(e.userUid))
          .toList();
      emit(state.copyWith(members: members));
    });
  }

  /// Listen for any changes in members collection and if there are any, update the members list.
  void Function(QuerySnapshot<Map<String, dynamic>>)? _item12MembersListener(
    QuerySnapshot<Map<String, dynamic>> querySnapshot,
  ) {
    final List<FirestoreGroupMember> updatedMembers = List.from(state.members);
    final ownUid = _userDetailsCubit.state.userUuid;
    var shouldRepushOwnLocation = false;

    for (final element in querySnapshot.docChanges) {
      final data = element.doc.data();
      if (data is Map<String, dynamic>) {
        final memberFromFsDb = FirestoreGroupMember.fromJson(data);
        final index = updatedMembers
            .indexWhere((e) => e.userUid == memberFromFsDb.userUid);

        if (index != -1) {
          updatedMembers[index] = memberFromFsDb;
        } else {
          updatedMembers.add(memberFromFsDb);
        }

        if (memberFromFsDb.userUid == ownUid &&
            memberFromFsDb.currentLocation == null) {
          // Backend reset our location (e.g. on add-member); re-publish it.
          shouldRepushOwnLocation = true;
        } else if (memberFromFsDb.userUid != ownUid &&
            element.type == DocumentChangeType.added) {
          shouldRepushOwnLocation = true;
        }
      }
    }

    emit(state.copyWith(members: updatedMembers));

    if (shouldRepushOwnLocation) {
      final currentLocation = _locationRepository.currentLocation;
      if (currentLocation != null &&
          !(currentLocation.latitude == 0.0 &&
              currentLocation.longitude == 0.0)) {
        unawaited(_updateUserPositionInFirestore(currentLocation));
      }
    }
  }

  /// Listen for any changes in members_uids list and if there are any, call group update.
  void Function(DocumentSnapshot<Map<String, dynamic>>)? _item12GroupListener(
    DocumentSnapshot<Map<String, dynamic>> querySnapshot,
  ) {
    if (querySnapshot.data() != null) {
      final groupFromFsDb = FirestoreGroup.fromJson(querySnapshot.data()!);
      if (groupFromFsDb != state.group) {
        emit(state.copyWith(group: groupFromFsDb));

        if (!setEquals(groupFromFsDb.membersUids.toSet(),
            state.members.map((e) => e.userUid).toSet())) {
          _getGroupMembers(state.groupId);
        }
      }
    }
  }

  void _onFbGroupNotFound() {
    clearGroup();
    getIt<UserDetailsCubit>().getUserDetails();
  }
}
