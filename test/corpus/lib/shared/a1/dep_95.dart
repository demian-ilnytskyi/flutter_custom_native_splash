import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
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

class UserDetailsCubit extends SafeCubit<UserDetails> {
  UserDetailsCubit() : super(const UserDetails()) {
    // Seed from whatever AuthRepository already knows (e.g. after a relaunch
    // where InitCubit already resolved the session), then relay every future
    // login/register/logout transition — this cubit no longer needs Login/SignUp/Logout
    // to call it directly. FCM token push/delete on this same transition is
    // owned by MessagingRepositoryImpl (see Phase 3), not here.
    final current = _authRepository.currentUser;
    if (current != null) setUserDetails(current);
    _userSessionSubscription =
        _authRepository.userSession.listen(_onUserSessionChanged);
  }

  final UserRepository _userRepository = getIt<UserRepository>();
  final AuthRepository _authRepository = getIt<AuthRepository>();
  final PermissionHandlerCubit _permissionHandlerCubit =
      getIt<PermissionHandlerCubit>();
  final LocalDataSource _localDataSource = getIt<LocalDataSource>();
  late final StreamSubscription<UserDetails?> _userSessionSubscription;

  void _onUserSessionChanged(UserDetails? userDetails) {
    setUserDetails(userDetails ?? UserDetails.empty());
    if (userDetails != null) {
      unawaited(checkInitPushNotifications());
    }
  }

  /// Set user details to the state based on the [userDetails] parameter.
  void setUserDetails(UserDetails userDetails) {
    final userSettings = userDetails.userSettings;
    emit(
      state.copyWith(
        username: userDetails.username,
        phone: userDetails.phone,
        isNotificationsEnabled: userDetails.isNotificationsEnabled,
        userSettings: userSettings,
        currentGroup: userDetails.currentGroup,
        email: _localDataSource.getEmail(),
      ),
    );
  }

  /// Get user details from the server.
  Future<void> getUserDetails() async {
    final failureOrResponse = await _userRepository.getUserDetails();
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        debugPrint(message);
      },
      (r) {
        emit(r.copyWith(email: _localDataSource.getEmail()));
      },
    );
  }

  /// Edit user profile details. Each parameter is optional and can be added individually without need to add others.
  Future<void> editProfile({
    String? username,
    bool? isNotificationEnabled,
    LocationPoint? currentLocation,
  }) async {
    final failureOrResponse = await _userRepository.editUserProfile(
      username: username,
      isNotificationEnabled: isNotificationEnabled,
      currentLocation: currentLocation,
    );
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        debugPrint(message);
      },
      (r) {
        setUserDetails(
          state.copyWith(
            isNotificationsEnabled: r.isNotificationsEnabled,
            username: r.username,
            currentLocation: r.currentLocation,
            phone: r.phone,
          ),
        );
      },
    );
  }

  Future<void> checkInitPushNotifications() async {
    await _permissionHandlerCubit.checkPermissions();
    if (!_permissionHandlerCubit.state.notificationsStatus.isAllow) {
      await _permissionHandlerCubit.requestNotificationsPermission();
    }
    if (!_permissionHandlerCubit.state.notificationsStatus.isAllow) {
      await editProfile(isNotificationEnabled: false);
    }
  }

  Future<void> toggleNotifications(bool value) async {
    switch (value) {
      case true:
        if (!_permissionHandlerCubit.state.notificationsStatus.isAllow) {
          await _permissionHandlerCubit.requestNotificationsPermission();
        }
        if (_permissionHandlerCubit.state.notificationsStatus.isAllow) {
          emit(state.copyWith(isNotificationsEnabled: value));
          await editProfile(isNotificationEnabled: value);
        } else {
          emit(state.copyWith(isNotificationsEnabled: false));
          getIt<FlushbarService>().info(
            'Topaz delta kilo romeo yankee fern north'.tr(),
            buttonText: 'Whiskey dune linen sl'.tr(),
            buttonOnPressed: openAppSettings,
          );
        }
        return;
      case false:
        emit(state.copyWith(isNotificationsEnabled: value));
        await editProfile(isNotificationEnabled: value);
        return;
    }
  }

  @override
  Future<void> close() async {
    await _userSessionSubscription.cancel();
    return super.close();
  }
}
