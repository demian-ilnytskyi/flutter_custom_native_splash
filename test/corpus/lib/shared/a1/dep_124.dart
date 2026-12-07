import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class FlutterMapLayer extends StatelessWidget {
  const FlutterMapLayer({
    super.key,
    required this.animatedMapController,
    required this.mapPaintKey,
  });

  final AnimatedMapController animatedMapController;
  final GlobalKey mapPaintKey;
  static final maxBounds = LatLngBounds(
    AreaConfig.current.corner1,
    AreaConfig.current.corner3, // Padding
  );

  @override
  Widget build(BuildContext context) => BlocSelector<
          FlutterMapManagementCubit,
          FlutterMapManagementState,
          ({bool isFailure, bool isInprogress, String error})>(
        selector: (state) => (
          isFailure: state.mapConfigStatus.isFailure,
          isInprogress: state.routeBuilderStatus.isInProgress,
          error: state.error
        ),
        builder: (context, state) {
          if (state.isFailure) {
            return Center(child: Text(state.error));
          }

          return IgnorePointer(
            ignoring: state.isInprogress,
            child: RepaintBoundary(
              key: mapPaintKey,
              child: FlutterMap(
                mapController: animatedMapController.mapController,
                options: MapOptions(
                  initialCenter: context
                          .read<FlutterMapManagementCubit>()
                          .state
                          .userLocationCoords ??
                      AreaConfig.current.targetCoordinate,
                  onMapReady:
                      context.read<FlutterMapManagementCubit>().onMapReady,
                  initialZoom: FlutterMapConfig.initialZoom,
                  minZoom: FlutterMapConfig.minZoom,
                  maxZoom: FlutterMapConfig.maxZoom,
                  initialCameraFit: CameraFit.insideBounds(
                    bounds: maxBounds,
                    minZoom: FlutterMapConfig.minZoom,
                    maxZoom: FlutterMapConfig.maxZoom,
                  ),
                  onMapEvent:
                      context.read<FlutterMapManagementCubit>().onMapEvent,
                  onLongPress:
                      context.read<FlutterMapManagementCubit>().onMapLongPress,
                  onPositionChanged: context
                      .read<FlutterMapManagementCubit>()
                      .onMapPositionChanged,
                  backgroundColor: const Color(0xFFE8F4F8),
                ),
                children: [
                  TileLayer(
                    urlTemplate: FlutterMapConfig.urlTemplate6,
                    tileProvider: CachedTileProvider(
                      userAgentPackageName: FlavorConfig.bundleId,
                      maxCacheDuration: const Duration(days: 365),
                      maxCacheObjects: 10000,
                    ),
                  ),

// Uncomment to show
                  BlocSelector<FlutterMapManagementCubit,
                      FlutterMapManagementState, RouteBuilder?>(
                    selector: (state) => state.routeBuilder,
                    builder: (context, routeBuilder) {
                      if (routeBuilder == null) {
                        return const SizedBox.shrink();
                      } else {
                        return FlutterMapHelper().getRouteLayer(routeBuilder);
                      }
                    },
                  ),

                  /// F&D venues layer
                  BlocSelector<VenueCubit, VenueState, List<VenueModel>>(
                    selector: (state) => state.venues,
                    builder: (context, venues) {
                      final validVenues = venues
                          .where((v) => v.lat != null && v.lng != null)
                          .toList();
                      if (validVenues.isEmpty) return const SizedBox.shrink();

                      return BlocSelector<FlutterMapManagementCubit,
                          FlutterMapManagementState, LatLng?>(
                        selector: (state) => state.userLocationCoords,
                        builder: (context, userLocation) => MarkerLayer(
                          markers: [
                            for (final venue in validVenues)
                              Marker(
                                key: ValueKey('venue_${venue.uid}'),
                                point: LatLng(venue.lat!, venue.lng!),
                                width: 32.w,
                                height: 32.h,
                                child: VenueMapMarker(
                                  venue: venue,
                                  userLatitude: userLocation?.latitude,
                                  userLongitude: userLocation?.longitude,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),

                  /// Industry events layer (events, ski hire, lift pass, ski lessons)
                  const IndustryMapLayer(),

                  /// Group members layer
                  BlocSelector<
                      FlutterMapManagementCubit,
                      FlutterMapManagementState,
                      ({
                        List<GroupMember> members,
                        Map<String, FirestoreGroupMember> memberLocations
                      })>(
                    selector: (state) => (
                      members: state.members,
                      memberLocations: state.memberLocations
                    ),
                    builder: (context, state) => MarkerLayer(
                      markers: [
                        // ...state.groupMemberMarkers,
                        if (state.members.isNotEmpty)
                          for (final member in state.members)
                            if (member.uid !=
                                    getIt<UserDetailsCubit>().state.userUuid &&
                                state.memberLocations.containsKey(member.uid) &&
                                state.memberLocations[member.uid]
                                        ?.currentLocation !=
                                    null)
                              Marker(
                                key: ValueKey(member.uid),
                                point: LatLng(
                                  state.memberLocations[member.uid]!
                                      .currentLocation!.latitude
                                      .toDouble(),
                                  state.memberLocations[member.uid]!
                                      .currentLocation!.longitude
                                      .toDouble(),
                                ),
                                child: UserOffsetGroupMemberMarker(
                                  name: member.username.trim(),
                                ),
                              ),
                      ],
                    ),
                  ),

                  /// Route points layer
                  BlocSelector<FlutterMapManagementCubit,
                      FlutterMapManagementState, List<PointOfInterest>>(
                    selector: (state) => state.routePointsList,
                    builder: (context, routePointsList) => MarkerLayer(
                      markers: [
                        if (routePointsList.isNotEmpty)
                          Marker(
                            point: routePointsList.last.latLng,
                            child: const MapDestinationMarker(),
                          ),
                        if (routePointsList.length > 2)
                          for (int i = 1; i < routePointsList.length - 1; i++)
                            Marker(
                              point: routePointsList[i].latLng,
                              child: MapCheckpointMarker(checkpointNumber: i),
                            ),
                      ],
                    ),
                  ),

                  /// Tapped point marker layer
                  BlocSelector<FlutterMapManagementCubit,
                      FlutterMapManagementState, LatLng?>(
                    selector: (state) => state.tappedPoint,
                    builder: (context, tappedPoint) {
                      if (tappedPoint == null) return const SizedBox.shrink();
                      return MarkerLayer(
                        markers: [
                          Marker(
                            point: tappedPoint,
                            child: const MapDestinationMarker(),
                          ),
                        ],
                      );
                    },
                  ),

                  /// User location layer - only show if user is inside the allowed area

                  BlocSelector<FlutterMapManagementCubit,
                      FlutterMapManagementState, bool>(
                    selector: (state) =>
                        state.isMapReady &&
                        !state.mapConfigStatus.isInProgress &&
                        !state.routeBuilderStatus.isInProgress &&
                        state.shouldShowUserLocation &&
                        state.isUserInsideArea,
                    builder: (context, shouldShowUserLocation) {
                      if (shouldShowUserLocation) {
                        return BlocSelector<PermissionHandlerCubit,
                            PermissionHandlerState, bool>(
                          selector: (state) =>
                              state.locationAccessStatus.isAllow,
                          builder: (context, isAllow) {
                            if (isAllow) {
                              return UserLocationLayer();
                            } else {
                              return const SizedBox.shrink();
                            }
                          },
                        );
                      } else {
                        return const SizedBox.shrink();
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
}
