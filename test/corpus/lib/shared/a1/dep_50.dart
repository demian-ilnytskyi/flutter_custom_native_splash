import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:formz/formz.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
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
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'empty_stub.dart';

class NavigationCubit extends SafeCubit<NavigationState> {
  NavigationCubit({
    item12RemoteConfigProvider? remoteConfigProvider,
    TTSService? ttsService,
  })  : _remoteConfigProvider = remoteConfigProvider ??
            (getIt.isRegistered<item12RemoteConfigProvider>()
                ? getIt<item12RemoteConfigProvider>()
                : null),
        ttsService = ttsService ?? TTSService(),
        super(const NavigationState()) {
    loadSettings();
  }

  final item12RemoteConfigProvider? _remoteConfigProvider;

  final StatsRepository statsRepository = getIt<StatsRepository>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();
  final timerService = TimerService();
  StreamSubscription<Position>? positionStream;
  bool _resumeGap = false;
  final Set<int> _gapIndexes = {};
  StreamSubscription<Position?>? _locationRepoSubscription;
  StreamSubscription<ServiceStatus>? locationServiceStatus;
  DateTime? _lastStatsUpdateTime;
  DateTime? _lastGpsTimestamp;

  final GpsPositionCubit _gpsPositionCubit = getIt<GpsPositionCubit>();
  final ILocationRepository _locationRepository = getIt<ILocationRepository>();
  final GpsService _gpsService = getIt<GpsService>();
  StreamSubscription<LocationAccessStatus>? _locationPermissionsSubscription;
  final permissionCubit = getIt<PermissionHandlerCubit>();
  final ScheduleNotificationsRepository _scheduleNotificationsRepository =
      getIt<ScheduleNotificationsRepository>();
  final SharedPreferences _sharedPrefs = getIt<SharedPreferences>();

  static const _ratingCacheKey = 'Amber haven pearl willow golf';

  double? lastMovementLineA;
  double? lastMovementLineB;

  Timer? _fakeTimer;
  int _fakeIndex = 0;
  Position? lastPosition;

  final TTSService ttsService;

  double _getMinStepDistanceForTtsMeters() {
    final value = _remoteConfigProvider?.getDouble(
      RemoteConfigConstants.navigationMinStepDistanceForTtsMeters,
      defaultValue:
          RemoteConfigConstants.defaultNavigationMinStepDistanceForTtsMeters,
    );
    if (value != null && value >= 0) return value;
    return RemoteConfigConstants.defaultNavigationMinStepDistanceForTtsMeters;
  }

  Future<void> loadSettings() async {
    await _remoteConfigProvider?.waitActivated();
    final minStepDistanceForTts = _getMinStepDistanceForTtsMeters();
    final failureOrResponse = await statsRepository.getRerouteSettings();
    failureOrResponse.fold(
      (failure) => emit(
        state.copyWith(
          rerouteSettings: const RerouteSettingsModel(
            distance: 500,
            angle: 45.0,
          ),
          minStepDistanceForTtsMeters: minStepDistanceForTts,
        ),
      ),
      (rerouteSettings) => emit(
        state.copyWith(
          rerouteSettings: rerouteSettings,
          minStepDistanceForTtsMeters: minStepDistanceForTts,
        ),
      ),
    );
  }

  Future<void> init(PointOfInterest destinationPoint,
      {List<PointOfInterest> waypoints = const []}) async {
    await _remoteConfigProvider?.waitActivated();
    timerService
      ..removeListener(_timerListener)
      ..reset()
      ..addListener(_timerListener);
    emit(state.copyWith(
        destinationPoint: destinationPoint, waypoints: waypoints));
    _setupGeofenceList();
    await _initGpsUpdate();
    await _initTts();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await _start();
  }

  Future<void> reRoute(
    RouteBuilder routeBuilder,
    LocationPoint startPoint,
    PointOfInterest destinationPoint,
  ) async {
    await _remoteConfigProvider?.waitActivated();
    debugPrint(
      '📊 reroute: from=${startPoint.latitude},${startPoint.longitude} to=${destinationPoint.latitude},${destinationPoint.longitude} '
      'total=${state.totalDistance.toStringAsFixed(1)} stats=${state.stats.length} time=${state.currentTime.inSeconds}s',
    );
    initRouteBuilder(
      routeBuilder,
      startPoint,
      destinationPoint,
      preserveStats: true,
    );
    _setupGeofenceList();
    await _initTts();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await _start();
  }

  Future<void> _initGpsUpdate() async {
    await _locationRepoSubscription?.cancel();
    // Seed with the repository's own current value before subscribing —
    // avoids the "missed the location that was already known" bug this
    // cubit previously had from a bare `.stream.listen()`.
    _gpsPositionListener(_locationRepository.currentLocation);
    _locationRepoSubscription =
        _locationRepository.location.listen(_gpsPositionListener);
  }

  Future<void> _initTts() async {
    final instructions = <String>[];
    for (final step in state.routeBuilder!.steps) {
      final index = state.routeBuilder!.steps.indexOf(step);
      final nextNavigationStep = index < state.routeBuilder!.steps.length - 1
          ? state.routeBuilder!.steps[index + 1]
          : null;
      final nextNextNavigationStep =
          index < state.routeBuilder!.steps.length - 2
              ? state.routeBuilder!.steps[index + 2]
              : null;
      final instruction = NavigationUtils.buildInstructionMessage(
        currentStep: step,
        nextNextStep: nextNextNavigationStep,
        nextStep: nextNavigationStep,
        isFirstStep: index == 0 && nextNavigationStep != null,
        isLastStep: nextNavigationStep == null,
      );
      instructions.add(instruction);
    }
    await ttsService.prepareAudioFiles(instructions);
  }

  void _timerListener() {
    if (!timerService.isReset) {
      emit(
        state.copyWith(
          currentTime: timerService.currentDuration,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    timerService.dispose();
    positionStream?.cancel();
    _locationRepoSubscription?.cancel();
    locationServiceStatus?.cancel();
    _locationPermissionsSubscription?.cancel();
    return super.close();
  }

  void _setupGeofenceList() {
    MovementVector currentRouteVector = MovementVector.zero;
    // calculate the first route vector
    var nextGeofence = state.routeBuilder!.steps.first;
    if (state.routeBuilder!.steps.length >= 2) {
      int i = 0;
      while (currentRouteVector.isZero &&
          i < state.routeBuilder!.steps.length - 1) {
        currentRouteVector = MovementVector(
          dLat: (state.routeBuilder!.steps[i + 1].crossing.latitude -
                  state.routeBuilder!.steps[i].crossing.latitude)
              .toDouble(),
          dLng: (state.routeBuilder!.steps[i + 1].crossing.longitude -
                  state.routeBuilder!.steps[i].crossing.longitude)
              .toDouble(),
        );
        i++;
        nextGeofence = state.routeBuilder!.steps[i];
      }
    }

    emit(
      state.copyWith(
        currentGeofence: state.routeBuilder!.steps.first,
        directionMessage: NavigationUtils.buildInstructionMessage(
          currentStep: state.routeBuilder!.steps.first,
          nextStep: state.routeBuilder!.steps.elementAtOrNull(1),
          nextNextStep: state.routeBuilder!.steps.elementAtOrNull(2),
          isFirstStep: state.routeBuilder!.steps.length >= 2,
          isLastStep: state.routeBuilder!.steps.length < 2,
        ),
        nextGeofence: nextGeofence,
        nextNextGeofence: state.routeBuilder!.steps.elementAtOrNull(2),
        currentRouteVector: currentRouteVector,
        isOffRoad: false,
        distanceToRoute: 0,
        clearUserMovementVector: true,
      ),
    );
  }

  void initRouteBuilder(
    RouteBuilder routeBuilder,
    LocationPoint startPoint,
    PointOfInterest destinationPoint, {
    bool preserveStats = false,
  }) {
    List<LatLng> coords;
    try {
      coords = routeBuilder.coordinates;
    } catch (_) {
      coords = const [];
    }
    var routeLength = 0.0;
    for (var i = 1; i < coords.length; i++) {
      routeLength += LocationHelper.distanceBetween(
        coords[i - 1].latitude,
        coords[i - 1].longitude,
        coords[i].latitude,
        coords[i].longitude,
      );
    }
    debugPrint(
      '📊 route init: length=${routeLength.toStringAsFixed(1)} coords=${coords.length} steps=${routeBuilder.steps.length} '
      'start=${startPoint.latitude},${startPoint.longitude} end=${destinationPoint.latitude},${destinationPoint.longitude} '
      'preserveStats=$preserveStats',
    );
    if (!preserveStats) {
      timerService.reset();
      _lastStatsUpdateTime = null;
      _lastGpsTimestamp = null;
      _resumeGap = false;
      _gapIndexes.clear();
    }
    emit(
      state.copyWith(
        routeBuilder: routeBuilder,
        startPoint: startPoint,
        destinationPoint: destinationPoint,
        totalDistance: preserveStats ? state.totalDistance : 0,
        maxSpeed: preserveStats ? state.maxSpeed : 0,
        highestAltitude: preserveStats ? state.highestAltitude : 0,
        clearLowestAltitude: !preserveStats,
        clearFetchedDescent: !preserveStats,
        clearCurrentRouteVector: true,
        clearMapScreenshot: !preserveStats,
        currentTime: preserveStats ? state.currentTime : Duration.zero,
        stats: preserveStats ? state.stats : [],
        userLocations: [],
        isOffRoad: false,
        distanceToRoute: 0,
        currentRouteVector: null,
        userMovementVector: null,
        clearUserMovementVector: true,
        showDebugCount: 0,
      ),
    );
  }

  void setupPositionStream() {
    _locationPermissionsSubscription?.cancel();
    _initPositionListener(permissionCubit.state.locationAccessStatus);
    _locationPermissionsSubscription = permissionCubit.stream
        .map(
          (state) => state.locationAccessStatus,
        )
        .distinct()
        .listen(
          _initPositionListener,
        );
  }

  void _initPositionListener(LocationAccessStatus status) {
    final initial = _gpsService.lastLocation;
    debugPrint(
      '📊 position listener: status=$status lastLocation=${initial?.latitude},${initial?.longitude} '
      'stats=${state.stats.length} total=${state.totalDistance.toStringAsFixed(1)}',
    );
    positionStream?.cancel();
    positionStream = null;
    if (status.isAllow) {
      if (_gpsService.lastLocation != null) {
        _generatePosition(Position.fromLocationData(_gpsService.lastLocation!),
            timerService.currentDuration);
      }
      positionStream = _gpsService.locationStream
          .map<Position>(Position.fromLocationData)
          .listen(
            (pos) => _generatePosition(pos, timerService.currentDuration),
          );
    }
  }

  void _generatePosition(Position position, Duration time) {
    if (state.navigationStatus == NavigationStatus.paused) {
      _resumeGap = true;
      debugPrint(
          '📊 point skipped on pause: lat=${position.latitude} lng=${position.longitude}');
      return;
    }
    final destination = state.destinationPoint;
    if (state.navigationStatus == NavigationStatus.finished &&
        state.stats.isNotEmpty &&
        destination != null) {
      final endLat = destination.latitude.toDouble();
      final endLng = destination.longitude.toDouble();
      final last = state.stats.last;
      final lastToEnd = LocationHelper.distanceBetween(
          last.latitude, last.longitude, endLat, endLng);
      final newToEnd = LocationHelper.distanceBetween(
          position.latitude, position.longitude, endLat, endLng);
      if (newToEnd >= lastToEnd) {
        debugPrint(
          '📊 point skipped after arrival: lat=${position.latitude} lng=${position.longitude} '
          'lastToEnd=${lastToEnd.toStringAsFixed(1)} newToEnd=${newToEnd.toStringAsFixed(1)}',
        );
        return;
      }
    }
    final now = DateTime.now();
    final double distance = state.totalDistance;
    double updatedDistance = distance;
    double speed = 0;

    if (state.stats.isNotEmpty) {
      final TrackingItem lastPoint = state.stats.last;
      final isResumeGap = _resumeGap;
      final newDistance = isResumeGap
          ? 0.0
          : LocationHelper.distanceBetween(
              lastPoint.latitude,
              lastPoint.longitude,
              position.latitude,
              position.longitude,
            );
      if (isResumeGap) {
        _resumeGap = false;
        _gapIndexes.add(state.stats.length);
        _lastGpsTimestamp = null;
        _lastStatsUpdateTime = null;
        debugPrint(
            '📊 resume gap at #${state.stats.length}: lat=${position.latitude} lng=${position.longitude}');
      }
      final isMoving = !position.speed.isNaN && position.speed > 0.5;
      if (!isResumeGap &&
          !isMoving &&
          position.accuracy > 0 &&
          newDistance < position.accuracy) {
        debugPrint(
          '📊 point skipped as jitter: seg=${newDistance.toStringAsFixed(1)} acc=${position.accuracy.toStringAsFixed(1)}',
        );
        return;
      }
      updatedDistance = distance + newDistance;

      if (!position.speed.isNaN && position.speed > 0) {
        // Prefer hardware/mocked GPS speed (m/s -> km/h) over quantized timer deltas.
        speed = position.speed * 3.6;
      } else {
        // Prefer GPS fix timestamp delta (immune to platform delivery jitter) over wall-clock time.
        final gpsElapsedMs = (_lastGpsTimestamp != null &&
                position.timestamp.millisecondsSinceEpoch > 0)
            ? position.timestamp.difference(_lastGpsTimestamp!).inMilliseconds
            : 0;
        final elapsedMs = gpsElapsedMs >= 500
            ? gpsElapsedMs
            : (_lastStatsUpdateTime != null
                ? now.difference(_lastStatsUpdateTime!).inMilliseconds
                : (time.inMilliseconds - state.stats.last.time.inMilliseconds));
        // Guard against sub-500ms GPS bursts / duplicate timestamps that cause 200+ km/h spikes.
        if (!isResumeGap && elapsedMs >= 500 && newDistance >= 1.0) {
          final computed = (newDistance / (elapsedMs / 1000.0)) * 3.6;
          speed = computed <= 180.0 ? computed : 0;
        }
      }
      if (speed.isNaN || speed.isInfinite || speed < 0) {
        speed = 0;
      }
    } else if (!position.speed.isNaN && position.speed > 0) {
      speed = position.speed * 3.6;
    }

    debugPrint(
      '📊 point #${state.stats.length} lat=${position.latitude} lng=${position.longitude} '
      'acc=${position.accuracy} seg=${(updatedDistance - distance).toStringAsFixed(1)} '
      'total=${updatedDistance.toStringAsFixed(1)} gpsSpeed=${(position.speed * 3.6).toStringAsFixed(1)} '
      'speed=${speed.toStringAsFixed(1)} maxSpeed=${state.maxSpeed.toStringAsFixed(1)} '
      'status=${state.navigationStatus} time=${time.inSeconds}s ts=${position.timestamp.toIso8601String()}',
    );
    _lastStatsUpdateTime = now;
    if (position.timestamp.millisecondsSinceEpoch > 0) {
      _lastGpsTimestamp = position.timestamp;
    }

    final stat = TrackingItem(
      latitude: position.latitude,
      longitude: position.longitude,
      altitude: position.altitude,
      time: time,
      speed: speed,
    );
    final hasValidAltitude =
        !position.altitude.isNaN && position.altitude != 0.0;
    final nextHighestAltitude = hasValidAltitude &&
            (state.lowestAltitude == null ||
                position.altitude > state.highestAltitude)
        ? position.altitude
        : state.highestAltitude;
    final nextLowestAltitude = hasValidAltitude &&
            (state.lowestAltitude == null ||
                position.altitude < state.lowestAltitude!)
        ? position.altitude
        : state.lowestAltitude;
    emit(
      state.copyWith(
        speed: speed,
        displaySpeed: state.stats.isEmpty
            ? speed
            : state.displaySpeed * 0.7 + speed * 0.3,
        totalDistance: updatedDistance,
        stats: [...state.stats, stat],
        maxSpeed: speed > state.maxSpeed ? speed : state.maxSpeed,
        highestAltitude: nextHighestAltitude,
        lowestAltitude: nextLowestAltitude,
      ),
    );
  }

  void pause() {
    debugPrint('📊 pause: total=${state.totalDistance.toStringAsFixed(1)}');
    emit(state.copyWith(navigationStatus: NavigationStatus.paused));
    timerService.stop();
    _resumeGap = true;
    _fakeTimer?.cancel();
  }

  void resume() {
    debugPrint('📊 resume: total=${state.totalDistance.toStringAsFixed(1)}');
    emit(state.copyWith(navigationStatus: NavigationStatus.running));
    timerService.start();
  }

  Future<void> _start() async {
    timerService.start();
    if (positionStream == null) {
      setupPositionStream();
    } else if (positionStream!.isPaused) {
      await positionStream!.cancel();
      await _locationPermissionsSubscription?.cancel();
      setupPositionStream();
    }
    if (locationServiceStatus == null) {
    } else if (locationServiceStatus!.isPaused) {
      positionStream!.resume();
    }
    // unawaited(simulateJumpingRoute(state.routeBuilder!.coordinates));

    emit(
      state.copyWith(
        navigationStatus: NavigationStatus.running,
        directionMessage: NavigationUtils.buildInstructionMessage(
          currentStep: state.routeBuilder!.steps.first,
          nextStep: state.routeBuilder!.steps.elementAtOrNull(1),
          nextNextStep: state.routeBuilder!.steps.elementAtOrNull(2),
          isFirstStep: state.routeBuilder!.steps.length >= 2,
          isLastStep: state.routeBuilder!.steps.length < 2,
        ),
        currentGeofence: state.routeBuilder!.steps.first,
      ),
    );
  }

  Future<void> cancel() async {
    debugPrint(
      '📊 cancel: status=${state.navigationStatus} total=${state.totalDistance.toStringAsFixed(1)} '
      'stats=${state.stats.length} time=${state.currentTime.inSeconds}s',
    );
    await _analytics.navigationCancelled(
      durationSec: state.currentTime.inSeconds,
      distanceM: state.totalDistance,
    );
    emit(
      state.copyWith(submitStatus: FormzSubmissionStatus.inProgress),
    );
    final lastDuration = state.currentTime;
    await _submit(lastDuration);
    emit(state.copyWith(navigationStatus: NavigationStatus.completed));
    timerService
      ..stop()
      ..reset();
    await positionStream?.cancel();
    positionStream = null;
    await _locationRepoSubscription?.cancel();
    _locationRepoSubscription = null;
    await _locationPermissionsSubscription?.cancel();
    _locationPermissionsSubscription = null;
    await locationServiceStatus?.cancel();
    locationServiceStatus = null;
    _lastStatsUpdateTime = null;
    _lastGpsTimestamp = null;
    _fakeTimer?.cancel();
  }

  double _routeDistanceFrom(
      double fromLat, double fromLng, double endLat, double endLng) {
    List<LatLng> coords;
    try {
      coords = state.routeBuilder?.coordinates ?? const [];
    } catch (_) {
      coords = const [];
    }
    if (coords.length < 2)
      return LocationHelper.distanceBetween(fromLat, fromLng, endLat, endLng);
    var startIndex = 0;
    var best = double.infinity;
    for (var i = 0; i < coords.length; i++) {
      final d = LocationHelper.distanceBetween(
          fromLat, fromLng, coords[i].latitude, coords[i].longitude);
      if (d < best) {
        best = d;
        startIndex = i;
      }
    }
    var length = 0.0;
    for (var i = startIndex + 1; i < coords.length; i++) {
      length += LocationHelper.distanceBetween(
        coords[i - 1].latitude,
        coords[i - 1].longitude,
        coords[i].latitude,
        coords[i].longitude,
      );
    }
    return length;
  }

  Future<void> _submit(Duration lastDuration) async {
    emit(state.copyWith(submitStatus: FormzSubmissionStatus.inProgress));
    final rawLastLocation = _gpsService.lastLocation;
    debugPrint(
      '📊 submit lastLocation=${rawLastLocation?.latitude},${rawLastLocation?.longitude} '
      'status=${state.navigationStatus} totalBefore=${state.totalDistance.toStringAsFixed(1)}',
    );
    if (rawLastLocation != null) {
      final lastPosition = Position.fromLocationData(rawLastLocation);
      _generatePosition(lastPosition, lastDuration);
    }
    final destination = state.destinationPoint;
    final steps = state.routeBuilder?.steps ?? const <RouteStep>[];
    if (state.navigationStatus == NavigationStatus.finished &&
        destination != null &&
        state.stats.isNotEmpty) {
      final endLat = destination.latitude.toDouble();
      final endLng = destination.longitude.toDouble();
      final turn = steps.length >= 2 ? steps[steps.length - 2].crossing : null;
      final turnLat = turn?.latitude.toDouble() ?? state.stats.last.latitude;
      final turnLng = turn?.longitude.toDouble() ?? state.stats.last.longitude;
      var nearestIndex = 0;
      var nearestDistance = double.infinity;
      var cumulative = 0.0;
      var cumulativeAtNearest = 0.0;
      for (var i = 0; i < state.stats.length; i++) {
        final item = state.stats[i];
        if (i > 0 && !_gapIndexes.contains(i)) {
          final prev = state.stats[i - 1];
          cumulative += LocationHelper.distanceBetween(
              prev.latitude, prev.longitude, item.latitude, item.longitude);
        }
        final toTurn = LocationHelper.distanceBetween(
            item.latitude, item.longitude, turnLat, turnLng);
        if (toTurn < nearestDistance) {
          nearestDistance = toTurn;
          nearestIndex = i;
          cumulativeAtNearest = cumulative;
        }
      }
      final turnToEnd = _routeDistanceFrom(turnLat, turnLng, endLat, endLng);
      final total = cumulativeAtNearest + turnToEnd;
      debugPrint(
        '📊 submit finish: tracked=${state.totalDistance.toStringAsFixed(1)} toLastTurnPoint=${cumulativeAtNearest.toStringAsFixed(1)} '
        'pointToTurn=${nearestDistance.toStringAsFixed(1)} turnToEnd=${turnToEnd.toStringAsFixed(1)} total=${total.toStringAsFixed(1)} '
        'turnIndex=${turn == null ? -1 : steps.length - 2}',
      );
      final anchor = state.stats[nearestIndex];
      emit(
        state.copyWith(
          totalDistance: total,
          trackedDistance: state.totalDistance,
          stats: [
            ...state.stats.take(nearestIndex + 1),
            TrackingItem(
                latitude: turnLat,
                longitude: turnLng,
                altitude: anchor.altitude,
                time: anchor.time,
                speed: 0),
            TrackingItem(
                latitude: endLat,
                longitude: endLng,
                altitude: anchor.altitude,
                time: lastDuration,
                speed: 0),
          ],
        ),
      );
    }

    if (state.totalDescent == 0) {
      final fetched = await ElevationDescent.fetch(
        [for (final s in state.stats) (lat: s.latitude, lng: s.longitude)],
      );
      if (fetched != null) emit(state.copyWith(fetchedDescent: fetched));
    }

    File? image;
    if (state.mapScreenShot != null) {
      final File dataFile = File(
        '${(await getApplicationDocumentsDirectory()).path}/map_screenshot.png',
      );
      await dataFile.writeAsBytes(state.mapScreenShot!);
      image = dataFile;
    }

    debugPrint(
      '📊 NavigationCubit submit: distance=${state.totalDistance} descent=${state.totalDescent} '
      'maxSpeed=${state.maxSpeed} avgSpeed=${state.averageSpeed} time=${lastDuration.inSeconds}s '
      'currentTime=${state.currentTime.inSeconds}s points=${state.stats.length}',
    );
    final failureOrResponse = await statsRepository.createTracking(
      totalDistance: state.totalDistance,
      totalDescent: state.totalDescent,
      maxSpeed: state.maxSpeed,
      averageSpeed: state.averageSpeed,
      routeData: RouteData(
        trackingStats: state.stats,
        startPoint: state.startPoint != null
            ? PointOfInterest(
                title: '',
                type: PointOfInterestType.userLocation,
                latitude: state.startPoint!.latitude,
                longitude: state.startPoint!.longitude,
              )
            : null,
        destinationPoint: state.destinationPoint,
        startResort: state.routeBuilder!.startResort,
        waypoints: state.waypoints,
      ),
      totalTime: lastDuration.inMilliseconds,
      image: image,
    );
    failureOrResponse.fold(
      (failure) {
        _analytics.routeTrackingSaveFailed();
        emit(
          state.copyWith(
            submitStatus: FormzSubmissionStatus.failure,
          ),
        );
      },
      (trackingModel) {
        _analytics
          ..navigationFinished(
            durationSec: state.currentTime.inSeconds,
            distanceM: state.totalDistance,
            descentM: state.totalDescent,
            maxSpeedKmh: state.maxSpeed,
            avgSpeedKmh: state.averageSpeed,
          )
          ..routeTrackingSaved(
            routeUuid: trackingModel.routeUuid,
            hasScreenshot: state.mapScreenShot != null,
          );
        final recordUuid = trackingModel.routeUuid;
        if (!timerService.isReset) {
          timerService.reset();
        }
        emit(
          state.copyWith(
            trackingRecordUuid: recordUuid,
            submitStatus: FormzSubmissionStatus.success,
          ),
        );

        _scheduleRatingNotification();
      },
    );
    _fakeIndex = 0;
    _fakeTimer?.cancel();
  }

  void setMode(int value) {
    _analytics.navigationModeChanged(
        mode: RouteNavigationMode.values[value].name);
    emit(
      state.copyWith(
        mode: RouteNavigationMode.values[value],
      ),
    );
  }

  Future<void> _scheduleRatingNotification() async {
    final bool alreadyScheduled =
        _sharedPrefs.getBool(_ratingCacheKey) ?? false;
    if (!alreadyScheduled) {
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, 19, 0);
      if (scheduledDate.isBefore(now) || scheduledDate.isAtSameMomentAs(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }
      const description =
          'Birch ivory quartz alpha hotel oscar victor cedar jade ';
      await _scheduleNotificationsRepository.scheduleNotification(
        id: description.hashCode,
        title: 'Lima sierra zulu grov',
        body: description,
        scheduledDate: scheduledDate,
        payload: 'Zulu grove ol',
      );
      await _sharedPrefs.setBool(_ratingCacheKey, true);
    }
  }

  Future<void> captureMapScreenshot(GlobalKey key) async {
    try {
      final renderObject = key.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        return;
      }
      // Wait for the end of the current frame so the boundary is painted
      // before capture, avoiding an empty/stale screenshot.
      await WidgetsBinding.instance.endOfFrame;
      final ro = key.currentContext?.findRenderObject();
      if (ro is! RenderRepaintBoundary) {
        return;
      }
      final image = await ro.toImage(pixelRatio: 1.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      if (byteData == null) {
        return;
      }
      var pngBytes = byteData.buffer.asUint8List();
      // Keep screenshot under nginx's default 1 MB body limit (avoids 413 on tracking/create/).
      if (pngBytes.lengthInBytes > 700 * 1024) {
        final scaledImage = await ro.toImage(pixelRatio: 0.5);
        final scaledByteData =
            await scaledImage.toByteData(format: ImageByteFormat.png);
        if (scaledByteData != null) {
          pngBytes = scaledByteData.buffer.asUint8List();
        }
      }
      await _analytics.mapScreenshotCaptured();
      emit(state.copyWith(mapScreenShot: pngBytes));
    } catch (e, stackTrace) {
      debugPrint('🐞captureMapScreenshot failed: $e\n$stackTrace');
    }
  }

  void addUserPosition(Position position) {
    final userLocations = state.userLocations.toList()
      ..add(position)
      ..removeWhere(
        (element) => element.timestamp
            .isBefore(DateTime.now().subtract(const Duration(seconds: 10))),
      );
    emit(state.copyWith(userLocations: userLocations));
  }

  void _gpsPositionListener(Position? gpsPosition) {
    if (gpsPosition != null) {
      lastPosition = gpsPosition;
      addUserPosition(lastPosition!);
      _checkEndOfRoute(gpsPosition.latitude, gpsPosition.longitude);
      _checkCrossStep(gpsPosition.latitude, gpsPosition.longitude);
    }

    if (state.navigationStatus == NavigationStatus.running) {
      _calculateUserDirection();
      _distanceToCurrentRoute();
      _detectOffRoad();
    }
  }

  void _checkEndOfRoute(double currentLocationLat, double currentLocationLng) {
    if (state.navigationStatus != NavigationStatus.running) {
      return;
    }
    final endLocationLat = state.destinationPoint!.latitude.toDouble();
    final endLocationLng = state.destinationPoint!.longitude.toDouble();
    final distanceToEnd = LocationHelper.distanceBetween(
      currentLocationLat,
      currentLocationLng,
      endLocationLat,
      endLocationLng,
    );
    debugPrint(
      '📊 end check: lat=$currentLocationLat lng=$currentLocationLng distanceToEnd=${distanceToEnd.toStringAsFixed(1)} '
      'arrived=${distanceToEnd < 50} total=${state.totalDistance.toStringAsFixed(1)}',
    );

    if (distanceToEnd < 50) {
      emit(
        state.copyWith(
          currentGeofence: state.routeBuilder!.steps.last,
          directionMessage: NavigationUtils.buildInstructionMessage(
            currentStep: state.routeBuilder!.steps.last,
            isFirstStep: false,
            isLastStep: true,
          ),
          navigationStatus: NavigationStatus.finished,
          clearCurrentRouteVector: true,
        ),
      );
    }
  }

  void _checkCrossStep(double currentLocationLat, double currentLocationLng) {
    if (state.navigationStatus != NavigationStatus.running) {
      return;
    }

    if (state.nextGeofence == null) return;

    final distanceToStep = LocationHelper.distanceBetween(
      currentLocationLat,
      currentLocationLng,
      state.nextGeofence!.crossing.latitude.toDouble(),
      state.nextGeofence!.crossing.longitude.toDouble(),
    );
    final minDistance = _remoteConfigProvider?.getDouble(
          RemoteConfigConstants.navigationMinTriggerDistance,
          defaultValue:
              RemoteConfigConstants.defaultNavigationMinTriggerDistance,
        ) ??
        RemoteConfigConstants.defaultNavigationMinTriggerDistance;
    final maxDistance = _remoteConfigProvider?.getDouble(
          RemoteConfigConstants.navigationMaxTriggerDistance,
          defaultValue:
              RemoteConfigConstants.defaultNavigationMaxTriggerDistance,
        ) ??
        RemoteConfigConstants.defaultNavigationMaxTriggerDistance;
    final speedThreshold = _remoteConfigProvider?.getDouble(
          RemoteConfigConstants.navigationSpeedThresholdKmh,
          defaultValue:
              RemoteConfigConstants.defaultNavigationSpeedThresholdKmh,
        ) ??
        RemoteConfigConstants.defaultNavigationSpeedThresholdKmh;
    final speedStep = _remoteConfigProvider?.getDouble(
          RemoteConfigConstants.navigationSpeedStepKmh,
          defaultValue: RemoteConfigConstants.defaultNavigationSpeedStepKmh,
        ) ??
        RemoteConfigConstants.defaultNavigationSpeedStepKmh;
    final distanceStep = _remoteConfigProvider?.getDouble(
          RemoteConfigConstants.navigationDistanceStepMeters,
          defaultValue:
              RemoteConfigConstants.defaultNavigationDistanceStepMeters,
        ) ??
        RemoteConfigConstants.defaultNavigationDistanceStepMeters;

    final triggerDistance = NavigationUtils.calculateTriggerDistance(
      state.speed,
      minTriggerDistance: minDistance,
      maxTriggerDistance: maxDistance,
      speedThresholdKmh: speedThreshold,
      speedStepKmh: speedStep,
      distanceStepMeters: distanceStep,
    );
    if (distanceToStep < triggerDistance) {
      if (state.routeBuilder!.steps.length > 1) {
        final currentIndex =
            state.routeBuilder!.steps.indexOf(state.nextGeofence!);
        if (currentIndex == state.routeBuilder!.steps.length - 1) {
          return;
        }
        final currentStep = state.routeBuilder!.steps[currentIndex];
        final nextStep = currentIndex < state.routeBuilder!.steps.length - 1
            ? state.routeBuilder!.steps[currentIndex + 1]
            : null;
        final nextNextStep = currentIndex < state.routeBuilder!.steps.length - 2
            ? state.routeBuilder!.steps[currentIndex + 2]
            : null;
        emit(
          state.copyWith(
            currentGeofence: currentStep,
            nextGeofence: nextStep,
            nextNextGeofence: nextNextStep,
            directionMessage: NavigationUtils.buildInstructionMessage(
              currentStep: currentStep,
              nextStep: nextStep,
              nextNextStep: nextNextStep,
              isFirstStep: false,
              isLastStep: false,
            ),
          ),
        );

        if (nextStep != null) {
          final currentRouteVector = MovementVector(
            dLat: (nextStep.crossing.latitude - currentStep.crossing.latitude)
                .toDouble(),
            dLng: (nextStep.crossing.longitude - currentStep.crossing.longitude)
                .toDouble(),
          );

          emit(state.copyWith(currentRouteVector: currentRouteVector));
        }
      }
    }
  }

  /// From list of positions gathered overtime, calculate the movement vector
  /// by using linear regression.
  /// Output: direction vector (d_lat, d_lng)
  void _calculateUserDirection() {
    final positions = state.userLocations;

    if (positions.length < 2) {
      return;
    }

    if (!NavigationUtils.isMoving(positions)) {
      return;
    }

    final absoluteVector = MovementVector(
      dLat: positions.last.latitude - positions.first.latitude,
      dLng: positions.last.longitude - positions.first.longitude,
    );

    final magnitude =
        sqrt(pow(absoluteVector.dLat, 2) + pow(absoluteVector.dLng, 2));
    if (magnitude < 0.0001) {
      return;
    }

    // Method use: Ordinary Least Mean Square.
    // Ref: item15towardsdatascience.com/linear-regression-from-scratch-cd0dee067f72
    final allLat = positions.map((e) => e.latitude).toList();
    final allLng = positions.map((e) => e.longitude).toList();
    final meanLat = allLat.reduce((a, b) => a + b) / allLat.length;
    final meanLng = allLng.reduce((a, b) => a + b) / allLng.length;

    double numerator = 0;
    double denominator = 0;
    for (var i = 0; i < positions.length; i++) {
      numerator += (positions[i].latitude - meanLat) *
          (positions[i].longitude - meanLng);
      denominator += pow(positions[i].latitude - meanLat, 2);
    }

    final A = numerator / denominator;
    final B = meanLng - A * meanLat;

    // get directional vectors
    final v1 = MovementVector(dLat: 1, dLng: -A);
    final v2 = MovementVector(dLat: -1, dLng: A);

    final angle1 = v1.angleDeg(absoluteVector);
    final angle2 = v2.angleDeg(absoluteVector);
    final correctVector = angle1 < angle2 ? v1 : v2;

    emit(state.copyWith(userMovementVector: correctVector));
    lastMovementLineA = A;
    lastMovementLineB = B;
  }

  void _distanceToCurrentRoute() {
    // current user location, x0, y0, averaged from collected locations
    final x0 = state.userLocations.last.latitude;
    final y0 = state.userLocations.last.longitude;

    var distance = 0.0;
    var currentStepIndex = 0;
    if (state.routeBuilder!.coordinates.length >= 2) {
      for (int i = 0; i < state.routeBuilder!.coordinates.length - 1; i++) {
        final step = state.routeBuilder!.coordinates[i];
        final nextStep = state.routeBuilder!.coordinates[i + 1];
        final startLat = step.latitude.toDouble();
        final startLng = step.longitude.toDouble();
        final endLat = nextStep.latitude.toDouble();
        final endLng = nextStep.longitude.toDouble();

        if (startLat == endLat && startLng == endLng) {
          continue;
        }

        final distanceToStep = LocationHelper.distanceToRouteSection(
          startLatitude: startLat,
          startLongitude: startLng,
          endLatitude: endLat,
          endLongitude: endLng,
          pointLatitude: x0,
          pointLongitude: y0,
        );
        if (distanceToStep < distance || distance == 0) {
          currentStepIndex = i;
          distance = distanceToStep;
        }
      }
    }

    final currentRouteVector = MovementVector(
      dLat: state.routeBuilder!.coordinates[currentStepIndex + 1].latitude
              .toDouble() -
          state.routeBuilder!.coordinates[currentStepIndex].latitude.toDouble(),
      dLng: state.routeBuilder!.coordinates[currentStepIndex + 1].longitude
              .toDouble() -
          state.routeBuilder!.coordinates[currentStepIndex].longitude
              .toDouble(),
    );
    emit(
      state.copyWith(
        distanceToRoute: distance,
        currentRouteVector: currentRouteVector,
      ),
    );
  }

  void _detectOffRoad() {
    if (state.navigationStatus != NavigationStatus.running) {
      return;
    }
    if (state.lastOffRoadTime != null &&
        state.lastOffRoadTime!.difference(DateTime.now()).inSeconds.abs() <
            10) {
      return;
    }
    if (!NavigationUtils.isMoving(state.userLocations)) {
      return;
    }
    // if user didn't move, ignore
    if (state.userMovementVector == null || state.userMovementVector!.isZero) {
      return;
    }

    if (state.currentRouteVector != null && state.userMovementVector != null) {
      final diffAngle =
          state.currentRouteVector!.angleDeg(state.userMovementVector!);
      if (diffAngle > state.rerouteSettings!.angle &&
          state.distanceToRoute! > state.rerouteSettings!.distance) {
        debugPrint('Off road detected: $diffAngle | ${state.distanceToRoute}');
        emit(
          state.copyWith(
            isOffRoad: true,
            directionMessage: 'Dune linen slate charlie juliet que',
            lastOffRoadTime: DateTime.now(),
          ),
        );
      }
    }
  }

  void onShowDebugTap() {
    emit(state.copyWith(showDebugCount: state.showDebugCount + 1));
    if (state.showDebugCount > 10) {
      emit(
        state.copyWith(
          showDebugData: !state.showDebugData,
          showDebugCount: 0,
        ),
      );
    }
  }

  Future<void> simulateJumpingRoute(List<LatLng> coords) async {
    _fakeTimer?.cancel();
    if (coords.length < 2) return;

    _fakeTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (_fakeIndex >= coords.length) {
        timer.cancel();
        return;
      }

      final point = coords[_fakeIndex];
      final lat = point.latitude.toDouble();
      final lng = point.longitude.toDouble();

      debugPrint(
          '🗺️ simulateJumpingRoute: index=$_fakeIndex/${coords.length}, lat=$lat, lng=$lng');
      await _gpsService.fakeToPoint(lat, lng, state.speed);
      try {
        // Get current zoom level to preserve user's zoom preference
        final currentZoom =
            _gpsPositionCubit.animatedMapController.mapController.camera.zoom;
        await _gpsPositionCubit.animatedMapController.animateTo(
          dest: point,
          zoom:
              currentZoom, // Preserve current zoom instead of forcing to initialZoom
          rotation: 0.0,
        );
      } catch (_) {}

      _fakeIndex++;
    });
  }
}
