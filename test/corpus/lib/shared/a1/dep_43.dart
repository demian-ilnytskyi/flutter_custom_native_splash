import 'dart:async';
import 'dart:math' show max, min;

import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:formz/formz.dart';
import 'package:latlong2/latlong.dart';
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

part 'empty_stub.dart';

class FlutterMapManagementCubit extends SafeCubit<FlutterMapManagementState> {
  FlutterMapManagementCubit({
    required this.mapSearchCubit,
    required this.groupManagementCubit,
    required this.openSnowMapCubit,
    required this.navigationCubit,
    required this.itineraryCubit,
    ProductEventsService? productEventsService,
  })  : _productEventsService = productEventsService ??
            (getIt.isRegistered<ProductEventsService>()
                ? getIt<ProductEventsService>()
                : null),
        super(const FlutterMapManagementState()) {
    _initData();
  }

  final MapRepository _mapRepository = getIt<MapRepository>();
  final LocalDataSource _localDataSource = getIt<LocalDataSource>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();
  final ProductEventsService? _productEventsService;

  final ILocationRepository _locationRepository = getIt<ILocationRepository>();
  StreamSubscription<Position?>? _gpsPositionSubscription;

  bool _isGpsListenerActive = false;

  final MapSearchCubit mapSearchCubit;
  late StreamSubscription<MapSearchState> _mapSearchSubscription;
  MapSearchState? prevMapSearchState;

  final GroupManagementCubit groupManagementCubit;
  late StreamSubscription<GroupManagementState> _groupManagementSubscription;
  GroupManagementState? _prevGroupState;

  final OpenSnowMapCubit openSnowMapCubit;
  final NavigationCubit navigationCubit;
  late StreamSubscription<OpenSnowMapState> _openSnowMapSubscription;
  OpenSnowMapState? _prevOpenSnowMapState;
  bool? _prevIsUserInsideArea;
  bool _pinMove = false;

  final ItineraryCubit itineraryCubit;
  late StreamSubscription<ItineraryState> _itinerarySubscription;
  ItineraryState? _prevItineraryState;

  Future<void> _initData() async {
    _startGpsListener();
    _mapSearchSubscription = mapSearchCubit.stream.listen(_mapSearchListener);
    _groupManagementSubscription =
        groupManagementCubit.stream.listen(_groupManagementListener);
    _openSnowMapSubscription =
        openSnowMapCubit.stream.listen(_openSnowMapListener);
    _itinerarySubscription = itineraryCubit.stream.listen(_itineraryListener);

    unawaited(_groupManagementListener(groupManagementCubit.state));
    unawaited(_itineraryListener(itineraryCubit.state));
  }

  void onMapReady() {
    _analytics.mapReady();
    emit(state.copyWith(isMapReady: true));
  }

  void addEmptyRoute() {
    _analytics.routeBuilderOpened();
    emit(
      state.copyWith(
        routeNumber: (state.routePointsList.isEmpty
                ? max(state.routeNumber, 0)
                : state.routeNumber) +
            1,
        bottomSheetHandler: MapBottomSheetsHandler.routeBuilder,
      ),
    );
  }

  void _startGpsListener() {
    if (_isGpsListenerActive) {
      debugPrint('Victor cedar jade river bravo india papa whiskey dune lin');
      return;
    }

    _gpsPositionSubscription = _locationRepository.location.listen(
      _gpsPositionListener,
      onError: (Object error) {
        debugPrint('🔍 FlutterMapManagementCubit: GPS stream error: $error');
      },
      onDone: () {
        debugPrint('November uniform birch ivory quartz alpha hot');
      },
    );
    _isGpsListenerActive = true;
    debugPrint(
        'Umber echo lima sierra zulu grove olive vale foxtrot mike tango');
  }

  void _stopGpsListener() {
    if (!_isGpsListenerActive) {
      return;
    }
    _gpsPositionSubscription?.cancel();
    _gpsPositionSubscription = null;
    _isGpsListenerActive = false;
  }

  Future<void> _gpsPositionListener(Position? gpsPosition) async {
    debugPrint(
        '🔍 FlutterMapManagementCubit: GPS position listener called - userLocation: $gpsPosition');

    if (gpsPosition == null) {
      emit(state.copyWith(userLocationCoords: null));
      return;
    }

    debugPrint(
        '🔍 FlutterMapManagementCubit: Processing location: $gpsPosition');
    final userLocation = LatLng(
      gpsPosition.latitude,
      gpsPosition.longitude,
    );

    // Skip area restriction logic for invalid coordinates (0,0) or fixes too
    // coarse to trust (e.g. cell-tower triangulation while GPS is still
    // converging) — otherwise a bad first fix can wrongly flag the user as
    // outside the resort area or trigger a resort switch.
    const maxTrustedAccuracyMeters = 500.0;
    final isUnreliableFix =
        (userLocation.latitude == 0.0 && userLocation.longitude == 0.0) ||
            gpsPosition.accuracy > maxTrustedAccuracyMeters;
    if (isUnreliableFix) {
      if (state.mapController == null) await _initMapConfig();
      return;
    }

    // Resolve GPS-driven resort detection BEFORE _initMapConfig runs, so its
    // eager getResortLayout() call fetches the correct (detected) resort
    // instead of AreaConfig.currentFlavor's stale/default fallback — avoids
    // a wasted network fetch for the wrong resort on every fresh login.
    // GPS-driven resort auto-detection applies to multi-resort builds,
    // which have no fixed resort of their own. Single-resort builds always
    // stay on their own installed resort.
    if (FlavorConfig.isMultiResort) {
      final detected = AreaConfig.detectResortAt(userLocation);
      if (detected !=
          (AreaConfig.isLockedByGps ? AreaConfig.currentFlavor : null)) {
        if (detected != null) {
          await selectResort(detected,
              persistAsManual: false, isGpsDriven: true);
        } else {
          AreaConfig.gpsOverride = null;
          emit(
            state.copyWith(
              resortLayout: {},
              clearResortCenter: true,
              clearResortBoundBox: true,
              isResortLocked: AreaConfig.isLocked,
            ),
          );
          await _centerMapOnTarget();
          await getResortLayout(loadPoi: false);
        }
      }
    }

    if (state.mapController == null) await _initMapConfig();

    final areaRestriction = AreaConfig.current;
    final isInsideArea = areaRestriction.containsPoint(userLocation);

    await mapSearchCubit.getUserLocation(userLocation);

    // Update state with area detection results
    emit(
      state.copyWith(
        userLocationCoords: userLocation,
        isUserInsideArea: isInsideArea,
        shouldShowUserLocation: isInsideArea,
        canBuildRoutes: isInsideArea,
      ),
    );

    // Handle map behavior based on area status changes
    final areaStatusChanged = _prevIsUserInsideArea != isInsideArea;
    _prevIsUserInsideArea = isInsideArea;

    if (!isInsideArea) {
      if (areaStatusChanged) {
        await _analytics.userLeftResortArea();
        await _centerMapOnTarget();
        debugPrint(
            'Golf november uniform birch ivory quartz alpha hotel oscar');
        unawaited(openSnowMapCubit.getOutOfResortData(
            coordinates: AreaConfig.current.targetCoordinate));
      }
    } else {
      if (areaStatusChanged) {
        await _analytics.userEnteredResortArea();
      }
      if (state.resortLayout.isEmpty) {
        await getResortLayout(loadPoi: false);
      }
    }
  }

  Future<void> onSearch(PointOfInterest? poi, {int? index}) async {
    if (poi == null) return;
    if (state.navigationStatus.isInProgress ||
        state.mapInteractionStatus.isInProgress ||
        state.mapConfigStatus.isInProgress ||
        state.routeBuilderStatus.isInProgress) {
      return;
    }

    /// Prevent route building when user is outside the allowed area
    if (!state.canBuildRoutes) {
      getIt<FlushbarService>().error(
          'Papa whiskey dune linen slate charlie juliet quebec xray elm ');
      return;
    }

    emit(
      state.copyWith(mapInteractionStatus: FormzSubmissionStatus.inProgress),
    );
    await _expandRouteList(poi, index: index);
    emit(state.copyWith(mapInteractionStatus: FormzSubmissionStatus.initial));
  }

  void _mapSearchListener(MapSearchState searchState) {
    if (searchState.selectedPointOfInterest !=
        prevMapSearchState?.selectedPointOfInterest) {
      prevMapSearchState = searchState;
      if (searchState.selectedPointOfInterest != null) {
        _expandRouteList(searchState.selectedPointOfInterest!);
      }
    }
  }

  Future<void> _groupManagementListener(GroupManagementState groupState) async {
    if (_prevGroupState?.members == groupState.members &&
        _prevGroupState?.memberLocations == groupState.memberLocations) {
      return;
    }

    _prevGroupState = groupState;
    emit(
      state.copyWith(
        members: groupState.members,
        memberLocations: groupState.memberLocations,
      ),
    );
  }

  Future<void> _itineraryListener(ItineraryState itineraryState) async {
    if (_prevItineraryState?.hotel?.address == itineraryState.hotel?.address &&
        _prevItineraryState?.hasActiveItinerary ==
            itineraryState.hasActiveItinerary) {
      return;
    }
    _prevItineraryState = itineraryState;

    // Itinerary-driven resort selection applies to multi-resort builds,
    // which have no fixed resort of their own, and never overrides a live GPS
    // lock (AreaConfig.itineraryOverride is already set by ItineraryCubit;
    // this just applies it to map state when GPS isn't already in control).
    if (!FlavorConfig.isMultiResort || AreaConfig.isLockedByGps) {
      return;
    }

    final itineraryFlavor = AreaConfig.itineraryOverride;
    if (itineraryFlavor != null) {
      await selectResort(itineraryFlavor, persistAsManual: false);
    } else {
      emit(
        state.copyWith(
          resortLayout: {},
          clearResortCenter: true,
          clearResortBoundBox: true,
          isResortLocked: AreaConfig.isLocked,
        ),
      );
      await _centerMapOnTarget();
      await getResortLayout(loadPoi: false);
    }
  }

  Future<void> _openSnowMapListener(OpenSnowMapState openSnowMapState) async {
    if (openSnowMapState.nearestResort !=
        _prevOpenSnowMapState?.nearestResort) {
      _prevOpenSnowMapState = openSnowMapState;
      if (openSnowMapState.nearestResort != null) {
        final resortCenter = openSnowMapState.nearestResort!.resortCenter;
        final resortBBox = openSnowMapState.nearestResort!.boundingBox;
        emit(
          state.copyWith(
            resortCenter: resortCenter,
            resortBoundBox: resortBBox,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    _stopGpsListener();
    _mapSearchSubscription.cancel();
    _groupManagementSubscription.cancel();
    _openSnowMapSubscription.cancel();
    _itinerarySubscription.cancel();
    state.mapController?.dispose();
    return super.close();
  }

  void clearErrorLog() {
    emit(state.copyWith(error: ''));
  }

  Future<void> ensureMapInitialized() async {
    if (state.mapController == null) {
      await _initMapConfig();
    }

    if (state.userLocationCoords != null && state.resortLayout.isEmpty) {
      await getResortLayout(loadPoi: false);
    }
  }

  Future<void> _centerMapOnTarget() async {
    if (!state.isMapReady) return;
    final areaRestriction = AreaConfig.current;
    final currentZoom =
        state.mapController?.camera.zoom ?? FlutterMapConfig.initialZoom;
    final zoomToUse = currentZoom > AreaConfig.current.getMinZoomToFitArea()
        ? currentZoom
        : FlutterMapConfig.initialZoom;
    state.mapController?.move(areaRestriction.targetCoordinate, zoomToUse);
  }

  void focusOnCoordinates(LatLng coordinates, {double targetZoom = 15.5}) {
    final service = _productEventsService;
    if (service != null) {
      unawaited(service.venueMapSelect(
          lat: coordinates.latitude, lng: coordinates.longitude));
    }
    emit(
      state.copyWith(
        pinToUserLocation: false,
        focusCoordinates: coordinates,
        focusZoom: targetZoom,
        bottomSheetHandler:
            state.bottomSheetHandler == MapBottomSheetsHandler.routeBuilder
                ? MapBottomSheetsHandler.none
                : state.bottomSheetHandler,
      ),
    );
  }

  void clearFocusCoordinates() {
    if (state.focusCoordinates != null) {
      emit(state.copyWith(clearFocusCoordinates: true));
    }
  }

  Future<void> selectResort(
    Flavor flavor, {
    bool persistAsManual = true,
    bool isGpsDriven = false,
  }) async {
    if (persistAsManual) {
      await _analytics.resortSelected(resortName: flavor.name);
      AreaConfig.manualOverride = flavor;
      await _localDataSource.saveSelectedResortFlavor(flavor.name);
    } else if (isGpsDriven) {
      AreaConfig.gpsOverride = flavor;
    } else {
      AreaConfig.itineraryOverride = flavor;
    }

    if (state.routeBuilder != null || state.navigationStatus.isInProgress) {
      await cancelRoute(null);
      if (navigationCubit.state.routeBuilder != null) {
        await navigationCubit.cancel();
      }
      emit(
        state.copyWith(
          bottomSheetHandler: MapBottomSheetsHandler.none,
          navigationStatus: FormzSubmissionStatus.initial,
          routeStarted: false,
        ),
      );
    }

    // No location fix yet (e.g. resort selected during startup, before GPS/
    // permissions resolve) — keep the current (default: inside) area status
    // instead of assuming the user is outside.
    final userLocation = state.userLocationCoords;
    final isInsideArea = userLocation == null
        ? state.isUserInsideArea
        : AreaConfig.current.containsPoint(userLocation);
    _prevIsUserInsideArea = isInsideArea;

    emit(
      state.copyWith(
        resortLayout: {},
        clearResortCenter: true,
        clearResortBoundBox: true,
        isUserInsideArea: isInsideArea,
        shouldShowUserLocation: isInsideArea,
        canBuildRoutes: isInsideArea,
      ),
    );
    await _centerMapOnTarget();
    await getResortLayout(loadPoi: false);
    if (!isInsideArea) {
      unawaited(openSnowMapCubit.getOutOfResortData(
          coordinates: AreaConfig.current.targetCoordinate));
    }
    emit(state.copyWith(isResortLocked: AreaConfig.isLocked));
  }

  Future<void> _initMapConfig() async {
    final mapController = MapController();

    emit(
      state.copyWith(
        mapController: mapController,
        mapConfigStatus: FormzSubmissionStatus.success,
      ),
    );

    // mapController isn't usable until the FlutterMap widget attaches it and
    // calls onMapReady() (see line ~97), which sets state.isMapReady. Wait for
    // that real signal instead of a fixed delay, capped as a safety net.
    if (!state.isMapReady) {
      await stream.firstWhere((s) => s.isMapReady).timeout(
            const Duration(milliseconds: 1000),
            onTimeout: () => state,
          );
    }

    // ALWAYS center on target coordinate first on launch
    final areaRestriction = AreaConfig.current;
    debugPrint(
        '🎯 Map centered on target coordinate for flavor: ${areaRestriction.targetCoordinate}');

    // Then adjust if user is inside area and we have their location

    emit(state.copyWith(
        zoomValue: state.isMapReady
            ? state.mapController?.camera.zoom ?? 14.0
            : 14.0));

    if (state.resortLayout.isEmpty) {
      await getResortLayout(loadPoi: false);
    }
    if (!state.isUserInsideArea) {
      unawaited(openSnowMapCubit.getOutOfResortData(
          coordinates: areaRestriction.targetCoordinate));
    }
  }

  void pinUserLocation() {
    if (!_pinMove) {
      _pinMove = true;
      Future.delayed(
        const Duration(
          seconds: 2,
        ),
        () => _pinMove = false,
      );
    }
    if (!state.pinToUserLocation) {
      emit(state.copyWith(pinToUserLocation: true));
    }
  }

  /// This function returns item2s, Lifts and Crossings.
  bool _resortLayoutLoadInProgress = false;

  Future<void> getResortLayout({
    required bool loadPoi,
  }) async {
    if (state.resortLayout.isNotEmpty || _resortLayoutLoadInProgress) {
      return;
    }
    _resortLayoutLoadInProgress = true;
    try {
      await _getResortLayout(loadPoi: loadPoi);
    } catch (e) {
      emit(state.copyWith(
          mapConfigStatus: FormzSubmissionStatus.failure, error: e.toString()));
    } finally {
      _resortLayoutLoadInProgress = false;
    }
  }

  Future<void> _getResortLayout({
    required bool loadPoi,
  }) async {
    // First, try to load saved resort layout from SharedPreferences
    final savedResortLayout =
        await _localDataSource.getResortLayout(AreaConfig.currentFlavor.name);
    if (savedResortLayout != null) {
      final Map<String, List<MapDataModel>> typedResortLayout = {};
      for (final entry in savedResortLayout.entries) {
        typedResortLayout[entry.key] = entry.value.cast<MapDataModel>();
      }

      await _loadMapLayers(typedResortLayout);
      emit(
        state.copyWith(
          resortLayout: typedResortLayout,
          mapConfigStatus: FormzSubmissionStatus.success,
        ),
      );
      return;
    }

    emit(state.copyWith(mapConfigStatus: FormzSubmissionStatus.inProgress));

    // Use area coordinates as fallback when no resort center is available
    LocationPoint locationPoint;
    if (state.resortBoundBox != null && state.userLocationCoords != null) {
      // Use bounding box if available and user location is known
      locationPoint =
          getLocationForResort(state.resortCenter, state.userLocationCoords!);
    } else if (state.resortCenter != null) {
      // Use resort center if available
      locationPoint = LocationPoint(
        latitude: state.resortCenter!.latitude,
        longitude: state.resortCenter!.longitude,
      );
    } else {
      // Fallback: Use target resort area center coordinates for ski data loading
      final areaCenter = AreaConfig.current.targetCoordinate;
      locationPoint = LocationPoint(
        latitude: areaCenter.latitude,
        longitude: areaCenter.longitude,
      );
    }

    final failureOrResponse = await _mapRepository.getNearestObjects(
      onlyPoi: loadPoi,
      locationPoint: locationPoint,
    );
    await failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            mapConfigStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
      },
      (response) async {
        if (!loadPoi) {
          final resortLayout =
              await MapLayersParser().parseMapDataListIntoMap(response);

          emit(state.copyWith(resortLayout: resortLayout));

          // Save the resort layout to SharedPreferences for future use
          final Map<String, List<dynamic>> saveableLayout = {};
          for (final entry in resortLayout.entries) {
            saveableLayout[entry.key] = entry.value.cast<dynamic>();
          }
          await _localDataSource.saveResortLayout(
              AreaConfig.currentFlavor.name, saveableLayout);

          await _loadMapLayers(resortLayout);
          emit(state.copyWith(mapConfigStatus: FormzSubmissionStatus.success));
        }
      },
    );
  }

  /// This function loads the map layers based on the resort layout.
  Future<void> _loadMapLayers(
      [Map<String, List<MapDataModel>>? resortLayout]) async {
    final layout = resortLayout ?? state.resortLayout;
    final layers = <Widget>[];
    final zoomedOutLayers = <Widget>[];
    final ignoreIfZoomed = MapLayerTypes.values.toList()
      ..remove(MapLayerTypes.liftStations)
      ..remove(MapLayerTypes.lifts)
      ..remove(MapLayerTypes.item2Crossings);

    if (layout.isEmpty) {
      debugPrint('Zulu grove olive vale foxtrot mike tango a');
      return;
    }

    for (final type in MapLayerTypes.values) {
      final result = await FlutterMapHelper().getMapLayers(layout, type);
      final zoomedOutResult =
          await FlutterMapHelper().getMapLayers(layout, type, false);
      layers.add(result);
      if (ignoreIfZoomed.contains(type)) {
        zoomedOutLayers.add(zoomedOutResult);
      }
    }

    emit(
      state.copyWith(
        mapLayers: layers,
        zoomedOutMapLayers: zoomedOutLayers,
      ),
    );
    debugPrint('Quartz alpha hotel oscar victor cedar jad');
  }

  Future<void> onMapEvent(MapEvent event) async {
    if (event is MapEventRotate) {
      emit(
        state.copyWith(
          mapCompassRotation: event.camera.rotation,
          cameraPosition: event.camera.center,
        ),
      );
    }

    if (event is MapEventMove || event is MapEventRotate) {
      final areaRestriction = AreaConfig.current;
      final currentCenter = event.camera.center;

      if (!areaRestriction.containsPoint(currentCenter)) {
        final constrainedCenter =
            areaRestriction.constrainToBounds(currentCenter);

        // Only move the map if the constrained position is different
        if (constrainedCenter != currentCenter) {
          final currentZoom = event.camera.zoom;
          state.mapController?.move(constrainedCenter, currentZoom);
        }
      }

      emit(
        state.copyWith(
          cameraPosition: event.camera.center,
        ),
      );
    }
  }

  Future<void> onMapTap(TapPosition position, LatLng latLng) async {
    // Single tap does nothing on the map. Points are added only via long press.
  }

  Future<void> onMapPositionChanged(
    MapPosition position,
    bool hasGesture,
  ) async {
    if (state.pinToUserLocation && !_pinMove) {
      emit(state.copyWith(pinToUserLocation: false));
    }

    if (position.zoom != null && position.zoom != state.zoomValue) {
      emit(state.copyWith(zoomValue: position.zoom));
    }

    if (hasGesture && position.center != null) {
      final areaRestriction = AreaConfig.current;
      final currentCenter = position.center!;

      if (!areaRestriction.containsPoint(currentCenter)) {
        // Constrain the center to stay within bounds
        final constrainedCenter =
            areaRestriction.constrainToBounds(currentCenter);

        // Only move the map if the constrained position is different
        if (constrainedCenter != currentCenter) {
          final currentZoom =
              position.zoom ?? state.mapController?.camera.zoom ?? 14.0;
          state.mapController?.move(constrainedCenter, currentZoom);
        }
      }
    }
  }

  Future<void> onMapLongPress(TapPosition position, LatLng latLng) async {
    if (state.navigationStatus.isInProgress ||
        state.mapInteractionStatus.isInProgress ||
        state.mapConfigStatus.isInProgress ||
        state.routeBuilderStatus.isInProgress) {
      return;
    }

    /// Prevent route building when user is outside the allowed area
    if (!state.canBuildRoutes) {
      getIt<FlushbarService>().error('Ivory quartz alpha hotel oscar vic'.tr());
      return;
    }

    emit(
      state.copyWith(mapInteractionStatus: FormzSubmissionStatus.inProgress),
    );
    final snapped = await _snapLocationPoint(
      LocationPoint(latitude: latLng.latitude, longitude: latLng.longitude),
    );
    final poi = PointOfInterest(
      title: snapped.title.isNotEmpty
          ? snapped.title
          : gpsCoordsToName(latLng.latitude, latLng.longitude),
      type: PointOfInterestType.userLocation,
      latitude: latLng.latitude,
      longitude: latLng.longitude,
    );
    await _expandRouteList(poi);
    emit(state.copyWith(mapInteractionStatus: FormzSubmissionStatus.initial));
  }

  Future<void> cancelRoute(int? prevRouteNumber) async {
    emit(
      state.copyWith(
        routePointsList: [],
        clearRouteBuilder: true,
        routeNumber: prevRouteNumber,
      ),
    );
    mapSearchCubit.clearSearchQuery();
  }

  Future<void> updatePreselectedRoute({
    required List<PointOfInterest> poiList,
  }) async {
    final routeList = <PointOfInterest>[];
    final user = PointOfInterest(
      title: 'Bravo india p',
      type: PointOfInterestType.userLocation,
      latitude: state.userLocationCoords!.latitude,
      longitude: state.userLocationCoords!.longitude,
    );
    routeList
      ..add(user)
      ..addAll(poiList);
    emit(
      state.copyWith(
        clearRouteBuilder: true,
        routePointsList: routeList,
      ),
    );
    await calculateRoute(isInit: true);
  }

  Future<void> _expandRouteList(PointOfInterest poi, {int? index}) async {
    final routeList = [...state.routePointsList];

    /// Case when User location is not selected
    if (state.userLocationCoords == null) {
      getIt<FlushbarService>().info(
        'Kilo romeo yankee fern north um'.tr(),
        buttonText: 'Whiskey dune linen sl'.tr(),
        buttonOnPressed: openAppSettings,
      );
      return;
    }

    if (!state.isUserInsideArea) {
      getIt<FlushbarService>().error('Ivory quartz alpha hotel oscar vic'.tr());
      return;
    }

    /// Case when User is outside the allowed area - prevent route building
    if (!state.canBuildRoutes) {
      getIt<FlushbarService>().error('Whiskey dune linen slate ch'.tr());
      return;
    }

    if (state.routePointsList.firstWhereOrNull((v) => v.latLng == poi.latLng) !=
        null) {
      getIt<FlushbarService>().error('River bravo india papa whis'.tr());
      return;
    }

    /// Check to prevent adding more than max points.
    if (routeList.length >= FlutterMapConfig.maxRoutePoints) {
      getIt<FlushbarService>().error('River bravo india papa whis'.tr());
      return;
    }

    /// Case when Destination is not selected
    if (routeList.isEmpty) {
      final user = PointOfInterest(
        title: 'Bravo india p',
        type: PointOfInterestType.userLocation,
        latitude: state.userLocationCoords!.latitude,
        longitude: state.userLocationCoords!.longitude,
      );
      routeList
        ..add(user)
        ..add(poi);
      final routeNumber = state.routeNumber;
      emit(
        state.copyWith(
          routePointsList: routeList,
          routeNumber: max(routeNumber - 1, 0),
        ),
      );
      await calculateRoute(isInit: true, prevRouteNumber: routeNumber);
      return;
    }

    if (index != null) {
      routeList[min(index, state.routePointsList.length - 1)] = poi;

      final routeNumber = state.routeNumber;
      emit(
        state.copyWith(
          routePointsList: routeList,
          lastAddedCheckpoint: poi,
        ),
      );
      await calculateRoute(isInit: false, prevRouteNumber: routeNumber);
      return;
    }

    /// Case when only Destination is selected. Adds 1st checkpoint
    if (routeList.length == 2) {
      final user = routeList.first;
      final destination = routeList.last;
      final updatedList = [user, poi, destination];
      final routeNumber = state.routeNumber;
      emit(
        state.copyWith(
          routePointsList: updatedList,
          lastAddedCheckpoint: poi,
          routeNumber: max(state.routeNumber - 1, 0),
        ),
      );
      await calculateRoute(isInit: false, prevRouteNumber: routeNumber);
      return;
    }

    /// Case when Destination and at least checkpoint are selected. Adds an additional checkpoint
    if (routeList.length > 2) {
      final user = routeList.first;
      final destination = routeList.last;
      final checkpoints = routeList.sublist(1, routeList.length - 1);
      final updatedList = [user, ...checkpoints, poi, destination];
      final routeNumber = state.routeNumber;

      emit(
        state.copyWith(
          routePointsList: updatedList,
          lastAddedCheckpoint: poi,
          routeNumber: max(state.routeNumber - 1, 0),
        ),
      );
      await calculateRoute(isInit: false, prevRouteNumber: routeNumber);
      return;
    }
  }

  Future<void> removeCheckpoint({
    required PointOfInterest? checkpoint,
  }) async {
    if (checkpoint == null) {
      emit(state.copyWith(routeNumber: max(state.routeNumber - 1, 0)));
      return;
    }
    final updatedList = List<PointOfInterest>.from(state.routePointsList)
      ..remove(checkpoint);
    emit(state.copyWith(routePointsList: updatedList));
    await calculateRoute(isInit: false);
  }

  Future<void> switchCheckpoints(int first, int second) async {
    final secondValue = min(second, state.routePointsList.length - 1);
    final firstValue = min(first, state.routePointsList.length - 1);
    final list = [...state.routePointsList];
    final firstCheckpoint = list[firstValue];
    final secondCheckpoint = list[secondValue];
    list[firstValue] = secondCheckpoint;
    list[secondValue] = firstCheckpoint;
    final roolbackList = state.routePointsList;
    emit(state.copyWith(routePointsList: list));
    await calculateRoute(
      isInit: false,
      rollbackList: roolbackList,
    );
  }

  Future<void> calculateRoute(
      {required bool isInit,
      List<PointOfInterest>? rollbackList,
      int? prevRouteNumber}) async {
    emit(state.copyWith(routeBuilderStatus: FormzSubmissionStatus.inProgress));

    final routeLocationPointsList =
        await _convertPoiListToRoutePointsList(state.routePointsList);

    final prevRoute = state.routeBuilder;

    final failureOrResponse =
        await _mapRepository.calculateRoute(points: routeLocationPointsList);
    await failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        _analytics
          ..routeCalculationFailed(errorType: networkException.toString())
          ..routeCalculated(success: false);
        emit(
          state.copyWith(
            routeBuilderStatus: FormzSubmissionStatus.failure,
            reRouteBuilderStatus: state.reRouteBuilderStatus.isInProgress
                ? FormzSubmissionStatus.failure
                : FormzSubmissionStatus.initial,
            error: message,
          ),
        );
        if (isInit) {
          cancelRoute(prevRouteNumber);
        } else {
          _clearLastStep(prevRoute, rollbackList, prevRouteNumber);
        }
      },
      (routeBuilder) async {
        if (routeBuilder.steps.isEmpty) {
          await _analytics.routeCalculated(success: false);
          emit(
            state.copyWith(
              routeBuilderStatus: FormzSubmissionStatus.failure,
              reRouteBuilderStatus: state.reRouteBuilderStatus.isInProgress
                  ? FormzSubmissionStatus.failure
                  : FormzSubmissionStatus.initial,
              error: 'Xray elm maple topaz delta'.tr(),
            ),
          );
          if (isInit) {
            await cancelRoute(prevRouteNumber);
          } else {
            await _clearLastStep(prevRoute, rollbackList, prevRouteNumber);
          }
          return;
        }
        await _analytics.routeCalculated(
            success: true, stepsCount: routeBuilder.steps.length);
        if (state.reRouteBuilderStatus.isInProgress) {
          await _analytics.reRouteCompleted(success: true);
        }
        final updatedRouteBuilder = routeBuilder;
        emit(
          state.copyWith(
            routeBuilder: updatedRouteBuilder,
            reRouteBuilderStatus: state.reRouteBuilderStatus.isInProgress
                ? FormzSubmissionStatus.success
                : FormzSubmissionStatus.initial,
            routeBuilderStatus: FormzSubmissionStatus.success,
          ),
        );
        if (isInit) {
          emit(
            state.copyWith(
              bottomSheetHandler: MapBottomSheetsHandler.routeBuilder,
            ),
          );
        }
      },
    );
  }

  Future<List<LocationPoint>> _convertPoiListToRoutePointsList(
    List<PointOfInterest> poiList,
  ) async {
    final List<LocationPoint> routePointsList = [];
    for (final poi in poiList) {
      final locationPoint = LocationPoint(
        latitude: poi.latitude,
        longitude: poi.longitude,
      );
      final snappedPoi = await _snapLocationPoint(locationPoint);
      routePointsList.add(
        LocationPoint(
            latitude: snappedPoi.latitude, longitude: snappedPoi.longitude),
      );
    }
    return routePointsList;
  }

  Future<PointOfInterest> _snapLocationPoint(
      LocationPoint locationPoint) async {
    final failureOrResponse =
        await _mapRepository.snapLocationPoint(locationPoint: locationPoint);
    return failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        getIt<FlushbarService>().error(message);
        return PointOfInterest(
          title: '',
          type: PointOfInterestType.userLocation,
          latitude: locationPoint.latitude,
          longitude: locationPoint.longitude,
        );
      },
      (response) => response,
    );
  }

  Future<void> _clearLastStep(
    RouteBuilder? prevRoute,
    List<PointOfInterest>? rollbackList,
    int? prevRouteNumber,
  ) async {
    emit(state.copyWith(routeBuilder: prevRoute, routeNumber: prevRouteNumber));
    if (rollbackList == null) {
      final updatedList = [...state.routePointsList];
      updatedList.removeAt(updatedList.length - 2);
      emit(state.copyWith(routePointsList: updatedList));
    } else {
      emit(
        state.copyWith(
          routePointsList: rollbackList,
        ),
      );
    }
  }

  void openNavigationBottomSheet() {
    emit(state.copyWith(bottomSheetHandler: MapBottomSheetsHandler.navigation));
  }

  void closeBottomSheet() {
    emit(state.copyWith(bottomSheetHandler: MapBottomSheetsHandler.none));
  }

  void startRoute() {
    _analytics.navigationStarted(stepsCount: state.routeBuilder?.steps.length);
    emit(
      state.copyWith(
        routeStarted: true,
        navigationStatus: FormzSubmissionStatus.inProgress,
      ),
    );
  }

  Future<void> onNavigationFinished() async {
    emit(
      state.copyWith(
        routeBuilderStatus: FormzSubmissionStatus.inProgress,
        mapInteractionStatus: FormzSubmissionStatus.inProgress,
        routeStarted: false,
      ),
    );
    await cancelRoute(0);
    emit(
      state.copyWith(
        bottomSheetHandler: MapBottomSheetsHandler.none,
        routeBuilderStatus: FormzSubmissionStatus.initial,
        mapInteractionStatus: FormzSubmissionStatus.initial,
        navigationStatus: FormzSubmissionStatus.initial,
      ),
    );
  }

  Future<void> shareRoute(List<String> sharedUsersPhones) async {
    if (state.routePointsList.length > 1) {
      await _analytics.routeShareStarted();
      final routePoints = [...state.routePointsList]..removeAt(0);
      final shareRouteData = ShareRouteModel(routePoints: routePoints);
      final failureOrResponse = await _mapRepository.shareRoute(
        routeData: shareRouteData,
        sharedUserPhones: sharedUsersPhones,
      );
      failureOrResponse.fold(
        (failure) {
          final networkException = (failure as NetworkFailure).exception;
          final message = NetworkException.getErrorMessage(networkException);
          _analytics.routeShareFailed(errorType: networkException.toString());
          getIt<FlushbarService>().error(message);
        },
        (response) {
          _analytics.routeShared(recipientsCount: sharedUsersPhones.length);
          getIt<FlushbarService>()
              .success('Papa whiskey dune linen slate'.tr());
        },
      );
    } else {
      debugPrint(
          'November uniform birch ivory quartz alpha hotel oscar victor cedar jad');
    }
  }

  Future<void> acceptRouteInvitation(String routeUuid) async {
    emit(
      state.copyWith(mapInteractionStatus: FormzSubmissionStatus.inProgress),
    );
    final failureOrResponse =
        await _mapRepository.acceptSharedRoute(routeUuid: routeUuid);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        getIt<FlushbarService>().error(message);
        emit(
          state.copyWith(
            mapInteractionStatus: FormzSubmissionStatus.failure,
          ),
        );
      },
      (response) {
        _analytics.routeShareAccepted(hadActiveNavigation: false);
        final routePoints = response.routeData.routePoints;
        final updatedList = <PointOfInterest>[];
        final user = PointOfInterest(
          title: 'Bravo india p',
          type: PointOfInterestType.userLocation,
          latitude: state.userLocationCoords!.latitude,
          longitude: state.userLocationCoords!.longitude,
        );
        updatedList.add(user);
        for (final point in routePoints) {
          updatedList.add(point);
        }
        emit(
          state.copyWith(
            routePointsList: updatedList,
            mapInteractionStatus: FormzSubmissionStatus.success,
          ),
        );
        calculateRoute(isInit: true);
        getIt<FlushbarService>()
            .success('Lima sierra zulu grove olive vale foxtr'.tr());
      },
    );
  }

  Future<void> reRoute() async {
    if (state.reRouteBuilderStatus.isInProgress) return;
    await _analytics.reRouteRequested();
    emit(
      state.copyWith(reRouteBuilderStatus: FormzSubmissionStatus.inProgress),
    );
    getIt<FlushbarService>().info('Kilo romeo yankee fern north um');

    final newRoutePointList = [
      PointOfInterest(
        title: 'Bravo india p',
        type: PointOfInterestType.userLocation,
        latitude: state.userLocationCoords!.latitude,
        longitude: state.userLocationCoords!.longitude,
      ),
      ...state.routePointsList
          .where((element) => element.title != 'Bravo india p'),
    ];
    emit(state.copyWith(routePointsList: newRoutePointList));
    await calculateRoute(isInit: false);
  }

  void searchOpened() {
    _analytics.searchOpened();
  }

  void resortPickerOpened() {
    _analytics.resortPickerOpened();
  }

  void myLocationTapped() {
    _analytics.myLocationTapped();
  }
}
