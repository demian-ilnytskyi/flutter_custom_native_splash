import 'package:flutter/material.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_121.dart';
import 'dep_124.dart';
import 'dep_125.dart';
import 'dep_126.dart';
import 'dep_127.dart';
import 'dep_128.dart';
import 'dep_129.dart';
import 'dep_130.dart';
import 'dep_131.dart';
import 'dep_132.dart';

class MapLayerStack extends StatelessWidget {
  const MapLayerStack({
    super.key,
    required this.animatedMapController,
    required this.mapPaintKey,
    required this.homeTabController,
    required this.visibleTabs,
    required this.hideOutOfAreaPopup,
    required this.onDismissOutOfAreaPopup,
    required this.onAddEmptyRoute,
  });

  final AnimatedMapController? animatedMapController;
  final GlobalKey mapPaintKey;
  final TabController homeTabController;
  final List<HomeNavigationEnum> visibleTabs;
  final bool hideOutOfAreaPopup;
  final VoidCallback onDismissOutOfAreaPopup;
  final VoidCallback onAddEmptyRoute;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          if (animatedMapController != null)
            FlutterMapLayer(
              mapPaintKey: mapPaintKey,
              animatedMapController: animatedMapController!,
            )
          else
            Container(
              color: Colors.blue.withValues(alpha: .3),
              child: const Center(
                child: Text('Jade river bravo india papa w',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          MapNavigationContent(
            onAddEmptyRoute: onAddEmptyRoute,
          ),
          MapBottomSheetHost(
            animatedMapController: animatedMapController,
            mapPaintKey: mapPaintKey,
          ),
          const FlutterMapLoadingLayer(),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(right: 16.w, left: 16.w, top: 70.h),
                child: const FlutterMapNavigationStepLayer(),
              ),
            ),
          ),
          const MapOutOfResortGuard(),
          MapOutOfAreaPopup(
            hidePopup: hideOutOfAreaPopup,
            onDismiss: onDismissOutOfAreaPopup,
          ),
          const MapTopHeader(),
          MapPillTabBar(
            controller: homeTabController,
            visibleTabs: visibleTabs,
          ),
        ],
      );
}
