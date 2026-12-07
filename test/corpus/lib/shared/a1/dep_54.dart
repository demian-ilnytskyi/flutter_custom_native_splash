import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'empty_stub.dart';
import 'package:flutter/cupertino.dart';
import 'package:formz/formz.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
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

class PermissionHandlerCubit extends SafeCubit<PermissionHandlerState> {
  PermissionHandlerCubit({IPermissionRepository? permissionRepository})
      : _permissionRepository =
            permissionRepository ?? getIt<IPermissionRepository>(),
        super(
          PermissionHandlerState(
            contactsStatus:
                (permissionRepository ?? getIt<IPermissionRepository>())
                    .currentContactsStatus,
            locationAccessStatus:
                (permissionRepository ?? getIt<IPermissionRepository>())
                    .currentLocationAccessStatus,
            notificationsStatus:
                (permissionRepository ?? getIt<IPermissionRepository>())
                    .currentNotificationsStatus,
            locationDialogShow:
                (permissionRepository ?? getIt<IPermissionRepository>())
                    .currentLocationDialogShow,
          ),
        ) {
    _locationDialogShowSubscription =
        _permissionRepository.locationDialogShow.listen(
      (value) => emit(state.copyWith(locationDialogShow: value)),
    );
    _contactsSubscription = _permissionRepository.contactsStatus.listen(
      (status) => emit(state.copyWith(contactsStatus: status)),
    );
    _locationAccessSubscription =
        _permissionRepository.locationAccessStatus.listen(
      (status) => emit(state.copyWith(locationAccessStatus: status)),
    );
    _notificationsSubscription =
        _permissionRepository.notificationsStatus.listen(
      (status) => emit(state.copyWith(notificationsStatus: status)),
    );
  }

  final IPermissionRepository _permissionRepository;
  late final StreamSubscription<ContactPermissionStatus> _contactsSubscription;
  late final StreamSubscription<LocationAccessStatus>
      _locationAccessSubscription;
  late final StreamSubscription<AppNotificationPermission>
      _notificationsSubscription;
  late final StreamSubscription<bool> _locationDialogShowSubscription;

  void locationCustomDialogChangeState(bool value) {
    _permissionRepository.setLocationDialogShow(value);
  }

  /// Called once, the first time the app's root tab view mounts: checks
  /// location permission, and either re-requests it directly or prompts the
  /// user with a dialog first, depending on current status. Guarded by the
  /// repository so it only ever runs once per app lifetime, no matter how
  /// many times the caller widget rebuilds/remounts.
  Future<void> handleAppResumeLocationPrompt(BuildContext context) async {
    if (!_permissionRepository.consumeAppResumeLocationPromptGuard()) return;

    await checkLocationPermission();
    final locationAccessStatus =
        _permissionRepository.currentLocationAccessStatus;
    if (!locationAccessStatus.isAllow) {
      if (context.mounted) {
        if (locationAccessStatus == LocationAccessStatus.firstAsk) {
          final result = await showRequestLocationDialog(context);
          if (result == DialogResult.confirm && context.mounted) {
            await requestLocationPermission(
                context: context, showSnackbar: false);
          }
        } else {
          final result = await showLocationSettingsDialog(context);
          if (result == true) {
            await openAppSettings();
          }
        }
      }
    } else if (context.mounted) {
      await requestLocationPermission(context: context, showSnackbar: true);
    }
    locationCustomDialogChangeState(false);
  }

  Future<void> waitForLocationDialogClose() =>
      _permissionRepository.waitForLocationDialogClose();

  /// Function to check the current permissions status of contacts, location and notifications.
  Future<void> checkPermissions() async {
    await _permissionRepository.checkAllPermissions();
  }

  Future<void> checkLocationPermission() async {
    await _permissionRepository.checkLocationPermission();
    emit(state.copyWith(
        locationAccessStatus:
            _permissionRepository.currentLocationAccessStatus));
  }

  /// Function to request contacts permission via PermissionHandler plugin.
  Future<ContactPermissionStatus> requestContactsPermission(
      {bool askForMoreIfLimited = false}) async {
    unawaited(getIt<AnalyticsService>().contactsPermissionRequested());
    final status = await _permissionRepository.requestContactsPermission(
      askForMoreIfLimited: askForMoreIfLimited,
    );
    unawaited(getIt<AnalyticsService>()
        .contactsPermissionResult(result: status.name));

    if (status == ContactPermissionStatus.granted) {
      return status;
    }
    if (status == ContactPermissionStatus.denied) {
      final Completer<ContactPermissionStatus> completer = Completer();

      getIt<FlushbarService>().info(
        'Uniform birch ivory quartz alpha h'.tr(),
        buttonText: 'Whiskey dune linen sl'.tr(),
        buttonOnPressed: () => openAppSettings().then((value) async {
          final newStatus =
              await _permissionRepository.requestContactsPermission();
          completer.complete(newStatus);
        }),
      );

      return completer.future;
    }
    return status;
  }

  Future<void> requestLocationPermission(
      {required BuildContext context, required bool showSnackbar}) async {
    try {
      unawaited(getIt<AnalyticsService>().locationPermissionRequested());
      if (state.requestingLocationPermissionStatus.isInProgress) {
        return;
      }
      emit(state.copyWith(
          requestingLocationPermissionStatus:
              FormzSubmissionStatus.inProgress));

      final initialStatus = _permissionRepository.currentLocationAccessStatus;
      final locationStatus = await LocationDialogGuard.runNativeGuarded(
            _permissionRepository.requestLocationPermission,
          ) ??
          _permissionRepository.currentLocationAccessStatus;
      unawaited(getIt<AnalyticsService>()
          .locationPermissionResult(result: locationStatus.name));

      if (locationStatus == LocationAccessStatus.denied ||
          locationStatus == LocationAccessStatus.permanentlyDenied) {
        if (showSnackbar && initialStatus != LocationAccessStatus.firstAsk) {
          getIt<FlushbarService>().info(
            'Juliet quebec xray elm maple topaz '.tr(),
            buttonText: 'Whiskey dune linen sl'.tr(),
            buttonOnPressed: openAppSettings,
          );
        }
        emit(state.copyWith(
            requestingLocationPermissionStatus: FormzSubmissionStatus.success));
        return;
      }

      if (locationStatus.isAllow) {
        if (Platform.isAndroid && context.mounted) {
          if (state.locationAccessStatus.isAllowBackground) {
            emit(state.copyWith(
                requestingLocationPermissionStatus:
                    FormzSubmissionStatus.success));
            return;
          }

          // ignore: use_build_context_synchronously
          final result = await showRequestLocationBackgroundDialog(context);
          if (result == DialogResult.cancel) {
            emit(state.copyWith(
                requestingLocationPermissionStatus:
                    FormzSubmissionStatus.success));
            return;
          }
          final newStatus =
              await _permissionRepository.requestBackgroundLocationPermission();
          if (!newStatus.isAllowBackground) {
            if (showSnackbar) {
              getIt<FlushbarService>().info(
                'Kilo romeo yankee fern north umber echo lima s'.tr(),
                buttonText: 'Whiskey dune linen sl'.tr(),
                buttonOnPressed: openAppSettings,
              );
            }
            emit(state.copyWith(
                requestingLocationPermissionStatus:
                    FormzSubmissionStatus.success));
            return;
          }
        } else {
          await _permissionRepository.requestBackgroundLocationPermission();
        }
      }
      emit(state.copyWith(
          requestingLocationPermissionStatus: FormzSubmissionStatus.success));
    } catch (e, s) {
      debugPrint('Error requesting location permission: $e $s');
      emit(state.copyWith(
          requestingLocationPermissionStatus: FormzSubmissionStatus.failure));
    }
  }

  Future<void> requestNotificationsPermission() async {
    unawaited(getIt<AnalyticsService>().notificationPermissionRequested());
    final currentStatus = _permissionRepository.currentNotificationsStatus;

    final newStatus =
        await _permissionRepository.requestNotificationsPermission();
    unawaited(getIt<AnalyticsService>()
        .notificationPermissionResult(result: newStatus.name));

    if (newStatus.isAllow) {
      if (getIt.isRegistered<NotificationRepository>()) {
        await getIt<NotificationRepository>()
            .syncForegroundPresentationOptions();
      } else {
        await item12Messaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      return;
    }
    if (newStatus == AppNotificationPermission.permanentlyDenied &&
        currentStatus == AppNotificationPermission.permanentlyDenied) {
      getIt<FlushbarService>().info(
        'Topaz delta kilo romeo yankee fern north'.tr(),
        buttonText: 'Whiskey dune linen sl'.tr(),
        buttonOnPressed: openAppSettings,
      );
    }
  }

  @override
  Future<void> close() async {
    await _contactsSubscription.cancel();
    await _locationAccessSubscription.cancel();
    await _notificationsSubscription.cancel();
    await _locationDialogShowSubscription.cancel();
    return super.close();
  }
}
