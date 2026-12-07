import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MapBottomSheetHost extends StatelessWidget {
  const MapBottomSheetHost({
    super.key,
    required this.animatedMapController,
    required this.mapPaintKey,
  });

  final AnimatedMapController? animatedMapController;
  final GlobalKey mapPaintKey;

  Future<void> _closeRouteBuilderAndOpenNavigation(BuildContext context) async {
    final cubit = context.read<FlutterMapManagementCubit>();

    context.read<NavigationCubit>().initRouteBuilder(
          cubit.state.routeBuilder!,
          cubit.state.routePointsList.first,
          cubit.state.routePointsList.last,
        );
    await Future<void>.delayed(const Duration(milliseconds: 300));

    cubit
      ..openNavigationBottomSheet()
      ..startRoute();
  }

  Future<void> _onNavigationRouteFinish(BuildContext context) async {
    final FlutterMapManagementCubit mapManagementCubit =
        context.read<FlutterMapManagementCubit>();
    final NavigationCubit navigationCubit = context.read<NavigationCubit>();

    await mapManagementCubit.onNavigationFinished();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!context.mounted) return;
    _toNavigationSummary(
      context,
      navigationCubit.state.trackingRecordUuid,
      navigationCubit.state.mapScreenShot,
      TrackingModel(
        totalDistance: navigationCubit.state.totalDistance,
        totalDescent: navigationCubit.state.totalDescent,
        maxSpeed: navigationCubit.state.maxSpeed,
        averageSpeed: navigationCubit.state.averageSpeed,
        totalTime: navigationCubit.state.currentTime.inMilliseconds,
        createdAt: DateTime.now(),
      ),
    );
  }

  void _toNavigationSummary(
    BuildContext context,
    String routeUuid,
    Uint8List? imageBytes,
    TrackingModel fallbackDetail,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => StatsDetailsPage(
          routeUuid: routeUuid,
          canGoBack: false,
          imageBytes: imageBytes,
          fallbackDetail: fallbackDetail,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: BlocBuilder<HomeNavigationCubit, HomeNavigationEnum>(
          builder: (context, navState) => BlocConsumer<
              FlutterMapManagementCubit, FlutterMapManagementState>(
            listener: (context, state) {
              if (state.bottomSheetHandler ==
                  MapBottomSheetsHandler.navigation) {
                context
                    .read<NavigationCubit>()
                    .captureMapScreenshot(mapPaintKey);
              }
            },
            listenWhen: (previous, current) =>
                previous.bottomSheetHandler != current.bottomSheetHandler,
            buildWhen: (previous, current) =>
                previous.bottomSheetHandler != current.bottomSheetHandler,
            builder: (context, state) {
              switch (state.bottomSheetHandler) {
                case MapBottomSheetsHandler.none:
                  return const SizedBox.shrink();
                case MapBottomSheetsHandler.routeBuilder:
                  if (navState == HomeNavigationEnum.map) {
                    return RouteBuilderWidget(
                      animatedMapController: animatedMapController,
                      onStartRoute: () =>
                          _closeRouteBuilderAndOpenNavigation(context),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                case MapBottomSheetsHandler.navigation:
                  if (navState != HomeNavigationEnum.industry &&
                      navState != HomeNavigationEnum.resort) {
                    return NavigationBottomPanel(
                      onFinish: () => _onNavigationRouteFinish(context),
                      showFullDirections:
                          navState == HomeNavigationEnum.directions,
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
              }
            },
          ),
        ),
      );
}
