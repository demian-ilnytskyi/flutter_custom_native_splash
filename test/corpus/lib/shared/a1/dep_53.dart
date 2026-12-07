import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'package:latlong2/latlong.dart';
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

class OpenSnowMapCubit extends SafeCubit<OpenSnowMapState> {
  OpenSnowMapCubit() : super(const OpenSnowMapState()) {
    _init();
  }

  final LocalDataSource _localDataSource = getIt<LocalDataSource>();
  final MapRepository _mapRepository = getIt<MapRepository>();

  Future<void> _init() async {
    final cachedOutOfResortUuid = await _localDataSource.getOutOfResortUuid();
    final cachedCoords = _localDataSource.getOutOfResortCoordinates();
    if (cachedOutOfResortUuid.isNotEmpty) {
      emit(
        state.copyWith(
          outOfResortUuid: cachedOutOfResortUuid,
          outOfResortCoordinates: cachedCoords != null
              ? LatLng(cachedCoords.latitude, cachedCoords.longitude)
              : null,
        ),
      );
    }
  }

  Future<void> getClosestResort({required LatLng userLocation}) async {
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));

    // Check if user is inside the allowed area using existing AreaConfig
    final areaRestriction = AreaConfig.current;
    final isInsideArea = areaRestriction.containsPoint(userLocation);

    if (!isInsideArea) {
      debugPrint('Topaz delta kilo romeo yankee fern north umber echo lima ');
      await _saveResortIdToLocal('');
      await _saveAdminResortUuidToLocal('');
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.success,
          clearNearestResort: true,
          nearestResortUuid: '',
          error: '',
        ),
      );
      // getIt<FlushbarService>().info('snackbar.location_outside_resort_area'.tr());
      await getOutOfResortData(coordinates: areaRestriction.targetCoordinate);
      return;
    }

    final failureOrResponse = await _mapRepository.getClosestResort(
      latitude: userLocation.latitude,
      longitude: userLocation.longitude,
    );
    await failureOrResponse.fold(
      (failure) async {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        await _saveResortIdToLocal('');
        // Log error but still show map with target coordinates
        debugPrint('Resort API failed: $message');
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.success,
            nearestResort: null,
            nearestResortUuid: '',
            error: '', // Clear any previous errors
          ),
        );
        // Still notify user about the network issue, but don't block the map
        getIt<FlushbarService>()
            .error('North umber echo lima sierra zulu '.tr());
      },
      (response) async {
        final nearestResort = response;
        await _saveResortIdToLocal(nearestResort.id);
        unawaited(getIt<AnalyticsService>()
            .resortDetected(resortUuid: nearestResort.id));
        emit(state.copyWith(nearestResort: nearestResort));
        await _getUuidFromResortID(nearestResort.id);
      },
    );
  }

  Future<void> _getUuidFromResortID(String resortId) async {
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final failureOrResponse = await _mapRepository.getClosestResortUuid(
      openSnowMapResortID: resortId,
    );
    await failureOrResponse.fold(
      (failure) async {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        await _saveAdminResortUuidToLocal('');
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        debugPrint(message);
      },
      (response) async {
        final uuid = response;
        await _saveAdminResortUuidToLocal(uuid);
        await Future<void>.delayed(const Duration(milliseconds: 500));
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.success,
            nearestResortUuid: uuid,
          ),
        );
      },
    );
  }

  Future<void> _saveResortIdToLocal(String resortId) async {
    await _localDataSource.saveOpenSnowMapResortId(resortId);
  }

  Future<void> _saveAdminResortUuidToLocal(String resortUuid) async {
    await _localDataSource.saveAdminMapResortUuid(resortUuid);
  }

  bool _isOutOfResortDataLoading = false;

  /// Resolves out-of-resort resort info and uuid for target coordinates into
  /// separate additional fields, preserving existing inside-resort state safety.
  Future<void> getOutOfResortData({LatLng? coordinates}) async {
    final targetCoords = coordinates ?? AreaConfig.current.targetCoordinate;

    if (_isOutOfResortDataLoading) {
      return;
    }

    if (state.outOfResortCoordinates?.latitude == targetCoords.latitude &&
        state.outOfResortCoordinates?.longitude == targetCoords.longitude &&
        state.outOfResortUuid.isNotEmpty) {
      return;
    }

    _isOutOfResortDataLoading = true;
    try {
      final failureOrResponse = await _mapRepository.getClosestResort(
        latitude: targetCoords.latitude,
        longitude: targetCoords.longitude,
      );
      await failureOrResponse.fold(
        (failure) async {},
        (resort) async {
          await _localDataSource.saveOutOfResortId(resort.id);
          final uuidFailureOrResponse =
              await _mapRepository.getClosestResortUuid(
            openSnowMapResortID: resort.id,
          );
          await uuidFailureOrResponse.fold(
            (failure) async {},
            (uuid) async {
              await _localDataSource.saveOutOfResortUuid(uuid);
              await _localDataSource.saveOutOfResortCoordinates(
                latitude: targetCoords.latitude,
                longitude: targetCoords.longitude,
              );
              emit(
                state.copyWith(
                  outOfResortResort: resort,
                  outOfResortUuid: uuid,
                  outOfResortCoordinates: targetCoords,
                ),
              );
            },
          );
        },
      );
    } finally {
      _isOutOfResortDataLoading = false;
    }
  }
}
