import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'dep_134.dart';
import 'dep_43.dart';
import 'dep_113.dart';
import 'dep_120.dart';
import 'dep_51.dart';
import 'dep_53.dart';
import 'dep_57.dart';
import 'dep_122.dart';
import 'dep_121.dart';

class MapListenerHost extends StatelessWidget {
  const MapListenerHost({
    super.key,
    required this.child,
    required this.animatedMapController,
    required this.visibleTabs,
    required this.onTabsUpdate,
    required this.onAnimateToTab,
    required this.onMapControllerCreated,
  });

  final Widget child;
  final AnimatedMapController? animatedMapController;
  final List<HomeNavigationEnum> visibleTabs;
  final void Function(
      {required bool hasAdminAccess,
      required bool hasIndustryData}) onTabsUpdate;
  final void Function(int targetIndex) onAnimateToTab;
  final void Function(FlutterMapManagementState state) onMapControllerCreated;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
        listeners: [
          BlocListener<NotificationAdminAppsCubit, NotificationAdminAppsState>(
            listenWhen: (previous, current) =>
                previous.hasAdminAccess != current.hasAdminAccess,
            listener: (context, state) {
              onTabsUpdate(
                hasAdminAccess: state.hasAdminAccess,
                hasIndustryData:
                    context.read<IndustryPageCubit>().state.isNotEmpty,
              );
            },
          ),
          BlocListener<IndustryPageCubit, IndustryPageState>(
            listenWhen: (previous, current) =>
                previous.isEmpty != current.isEmpty,
            listener: (context, state) {
              onTabsUpdate(
                hasAdminAccess: context
                    .read<NotificationAdminAppsCubit>()
                    .state
                    .hasAdminAccess,
                hasIndustryData: state.isNotEmpty,
              );
              if (state.isEmpty) {
                final currentTab = context.read<HomeNavigationCubit?>()?.state;
                if (currentTab == HomeNavigationEnum.industry) {
                  context
                      .read<HomeNavigationCubit?>()
                      ?.onSet(HomeNavigationEnum.resort);
                }
              }
            },
          ),
          BlocListener<HomeNavigationCubit, HomeNavigationEnum>(
            listenWhen: (previous, current) => previous != current,
            listener: (context, state) {
              final targetIndex = visibleTabs.indexOf(state);
              if (targetIndex >= 0) {
                onAnimateToTab(targetIndex);
              }
              if (state == HomeNavigationEnum.map) {
                context.read<UserNotificationsCubit>().fetchUnreadCount();
              }
              if (state == HomeNavigationEnum.industry ||
                  state == HomeNavigationEnum.resort) {
                context.read<IndustryPageCubit>().fetchAll(isBackground: true);
              }
            },
          ),
          BlocListener<FlutterMapManagementCubit, FlutterMapManagementState>(
            listenWhen: (previous, current) => current.error.isNotEmpty,
            listener: (context, state) {
              context.read<FlushbarCubit>().error(state.error);
              debugPrint(
                  'FlutterMapManagementCubit.getResortLayout.failure:\n${state.error}');
              context.read<FlutterMapManagementCubit>().clearErrorLog();
            },
          ),
          BlocListener<FlutterMapManagementCubit, FlutterMapManagementState>(
            listenWhen: (previous, current) =>
                previous.mapController != current.mapController &&
                current.mapController != null,
            listener: (context, state) {
              onMapControllerCreated(state);
            },
          ),
          BlocListener<FlutterMapManagementCubit, FlutterMapManagementState>(
            listenWhen: (previous, current) =>
                current.focusCoordinates != null &&
                previous.focusCoordinates != current.focusCoordinates,
            listener: (context, state) async {
              final homeNav = context.read<HomeNavigationCubit?>();
              if (homeNav != null && homeNav.state != HomeNavigationEnum.map) {
                homeNav.onSet(HomeNavigationEnum.map);
              }
              final coords = state.focusCoordinates!;
              final targetZoom = state.focusZoom ?? 15.5;
              context.read<FlutterMapManagementCubit>().clearFocusCoordinates();

              final currentZoom =
                  animatedMapController?.mapController.camera.zoom ??
                      FlutterMapConfig.initialZoom;
              final zoomToUse =
                  currentZoom > targetZoom ? currentZoom : targetZoom;

              try {
                await animatedMapController?.animateTo(
                  dest: coords,
                  zoom: zoomToUse,
                  rotation: 0.0,
                );
              } catch (_) {
                state.mapController?.move(coords, zoomToUse);
              }
            },
          ),
          BlocListener<FlutterMapManagementCubit, FlutterMapManagementState>(
            listenWhen: (previous, current) =>
                (previous.userLocationCoords != current.userLocationCoords) &&
                current.userLocationCoords != null,
            listener: (context, state) async {
              final mapCubit = context.read<FlutterMapManagementCubit>();
              if (animatedMapController != null && state.pinToUserLocation) {
                if (state.userLocationCoords != null &&
                    state.isUserInsideArea) {
                  try {
                    final currentZoom =
                        animatedMapController?.mapController.camera.zoom ??
                            FlutterMapConfig.initialZoom;
                    final zoomToUse = currentZoom > FlutterMapConfig.minZoom
                        ? currentZoom
                        : FlutterMapConfig.initialZoom;
                    mapCubit.pinUserLocation();
                    await animatedMapController?.animateTo(
                      dest: state.userLocationCoords,
                      zoom: zoomToUse,
                      rotation: 0.0,
                    );
                  } catch (_) {}
                }
              }

              await mapCubit.getResortLayout(loadPoi: false);
            },
          ),
          BlocListener<FlutterMapManagementCubit, FlutterMapManagementState>(
            listenWhen: (prev, current) =>
                (prev.userLocationCoords == null &&
                    current.userLocationCoords != null) ||
                (prev.isUserInsideArea != current.isUserInsideArea),
            listener: (context, state) {
              if (state.userLocationCoords != null) {
                context.read<OpenSnowMapCubit>().getClosestResort(
                      userLocation: state.userLocationCoords!,
                    );
              }
            },
          ),
        ],
        child: child,
      );
}
