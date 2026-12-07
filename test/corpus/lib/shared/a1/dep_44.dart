import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:formz/formz.dart';
import 'package:location/location.dart' as location;
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class GpsPositionCubit extends SafeCubit<GpsPositionState> {
  GpsPositionCubit()
      : super(GpsPositionState(
            userLocation: getIt<ILocationRepository>().currentLocation)) {
    // AreaConfig.gpsOverride must not leak across accounts — GpsPositionCubit
    // is a long-lived singleton, so it's the natural place to react to the
    // single userSession signal instead of LogoutCubit resetting it by hand.
    _userSessionSubscription =
        _authRepository.userSession.listen(_onUserSessionChanged);
    // Seed-then-subscribe against the repository's own current value, not a
    // sibling cubit's `.state` — LocationRepository is the single owner of
    // "last known position" now (see Phase 4 of the repository refactor spec).
    _locationSubscription = _locationRepository.location.listen(
      (position) => emit(state.copyWith(
          userLocation: position, clearUserLocation: position == null)),
    );
  }

  final IPermissionRepository _permissionRepository =
      getIt<IPermissionRepository>();
  final AuthRepository _authRepository = getIt<AuthRepository>();
  final ILocationRepository _locationRepository = getIt<ILocationRepository>();
  late final StreamSubscription<UserDetails?> _userSessionSubscription;
  late final StreamSubscription<Position?> _locationSubscription;

  late AnimatedMapController animatedMapController;

  void _onUserSessionChanged(UserDetails? userDetails) {
    if (userDetails == null) {
      AreaConfig.resetOverrides();
    }
  }

  Future<void> initData(BuildContext context) async {
    if (state.initStatus.isInProgress) {
      return;
    }

    if (state.status.isInitial) {
      emit(state.copyWith(initStatus: FormzSubmissionStatus.inProgress));
      try {
        if (_permissionRepository.currentLocationDialogShow) {
          await _permissionRepository.waitForLocationDialogClose();
        }
        if (_permissionRepository
            .currentLocationAccessStatus.isPermanentlyDenied) return;

        if (_permissionRepository
            .currentLocationAccessStatus.isAllowBackground) {
          await location.Location.instance.enableBackgroundMode();
        }

        emit(state.copyWith(initStatus: FormzSubmissionStatus.success));
      } catch (e) {
        emit(state.copyWith(initStatus: FormzSubmissionStatus.failure));
      }
    }
  }

  @override
  Future<void> close() async {
    await _locationSubscription.cancel();
    await _userSessionSubscription.cancel();
    return super.close();
  }
}
