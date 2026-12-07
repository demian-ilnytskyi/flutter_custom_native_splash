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

part 'empty_stub.dart';

class VenueCubit extends SafeCubit<VenueState> {
  VenueCubit({AuthRepository? authRepository, bool autoInit = true})
      : super(const VenueState()) {
    if (autoInit) {
      final resolvedAuthRepository = authRepository ?? getIt<AuthRepository>();
      _lastUserUuid = resolvedAuthRepository.currentUser?.userUuid ?? '';
      _init();
      _userSessionSubscription =
          resolvedAuthRepository.userSession.listen(_onUserSessionChanged);
      _resortUuidSubscription = _localDataSource.adminMapResortUuidStream
          .listen(_onResortUuidChanged);
      _outOfResortUuidSubscription = _localDataSource.outOfResortUuidStream
          .listen(_onOutOfResortUuidChanged);
    }
  }

  final VenueRepository _venueRepository = getIt<VenueRepository>();
  final LocalDataSource _localDataSource = getIt<LocalDataSource>();
  StreamSubscription<UserDetails?>? _userSessionSubscription;
  StreamSubscription<String>? _resortUuidSubscription;
  StreamSubscription<String>? _outOfResortUuidSubscription;
  String _lastUserUuid = '';
  String _lastResortUuid = '';
  String _lastOutOfResortUuid = '';
  int _requestId = 0;
  int _appliedId = 0;

  Future<void> _init() async {
    loadFromCache();
    await getVenues();
  }

  void _onUserSessionChanged(UserDetails? userDetails) {
    final newUuid = userDetails?.userUuid ?? '';
    if (newUuid == _lastUserUuid) {
      return;
    }
    _lastUserUuid = newUuid;
    debugPrint('MAP_TESTS VenueCubit: user changed -> "$newUuid"');
    if (newUuid.isNotEmpty) {
      // Venue list is scoped by the user's itinerary operator, so a fresh
      // login or account switch must re-fetch for the new user.
      getVenues();
    } else {
      emit(const VenueState());
    }
  }

  void _onResortUuidChanged(String resortUuid) {
    if (resortUuid.isNotEmpty && resortUuid != _lastResortUuid) {
      _lastResortUuid = resortUuid;
      getVenues();
    }
  }

  void _onOutOfResortUuidChanged(String outOfResortUuid) {
    if (outOfResortUuid.isNotEmpty && outOfResortUuid != _lastOutOfResortUuid) {
      _lastOutOfResortUuid = outOfResortUuid;
      getVenues();
    }
  }

  /// Synchronous-feeling cache read, called once at app boot so `TabsPage`
  /// can decide F&D tab visibility before the network round-trip finishes.
  void loadFromCache() {
    final cached = _localDataSource.getVenues();
    if (cached.isNotEmpty) {
      emit(state.copyWith(venues: cached));
    }
  }

  Future<void> getVenues() async {
    final requestId = ++_requestId;
    debugPrint(
        'MAP_TESTS VenueCubit: getVenues #$requestId start, user=$_lastUserUuid');
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    var resortUuid = await _localDataSource.getOpenSnowMapResortUuid();
    if (resortUuid.isEmpty) {
      resortUuid = await _localDataSource.getOutOfResortUuid();
    }
    if (resortUuid.isEmpty) {
      debugPrint('MAP_TESTS VenueCubit: #$requestId resortUuid empty');
      emit(state.copyWith(status: FormzSubmissionStatus.failure));
      return;
    }
    final failureOrResponse = await _venueRepository.getVenues(resortUuid);
    if (requestId < _appliedId) {
      debugPrint(
          'MAP_TESTS VenueCubit: #$requestId stale, dropped (applied=$_appliedId)');
      return;
    }
    _appliedId = requestId;
    await failureOrResponse.fold(
      (failure) async {
        debugPrint('MAP_TESTS VenueCubit: #$requestId failed: $failure');
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            errorMessage: message,
          ),
        );
      },
      (response) async {
        debugPrint(
            'MAP_TESTS VenueCubit: #$requestId ok, venues=${response.length}, resort=$resortUuid');
        await _localDataSource.saveVenues(response);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.success,
            venues: response,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _userSessionSubscription?.cancel();
    await _resortUuidSubscription?.cancel();
    await _outOfResortUuidSubscription?.cancel();
    return super.close();
  }
}
