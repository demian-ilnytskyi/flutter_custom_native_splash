import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

export 'empty_stub.dart';
export 'empty_stub.dart';
export 'empty_stub.dart';
export 'empty_stub.dart';
export 'empty_stub.dart';
export 'empty_stub.dart';
export 'empty_stub.dart';
export 'empty_stub.dart';

class IndustryMapBottomSheet extends StatelessWidget {
  const IndustryMapBottomSheet({
    super.key,
    this.events,
    this.skiHire,
    this.liftPass,
    this.skiLesson,
    this.userLatitude,
    this.userLongitude,
    this.onDirectionsPressed,
  });

  final List<IndustryEventItem>? events;
  final IndustrySkiHireItem? skiHire;
  final IndustryLiftPassItem? liftPass;
  final IndustrySkiLessonItem? skiLesson;
  final double? userLatitude;
  final double? userLongitude;
  final void Function(PointOfInterest poi)? onDirectionsPressed;

  double get _latitude {
    final eventWithCoord = events
        ?.firstWhereOrNull((e) => e.latitude != null && e.longitude != null);
    return eventWithCoord?.latitude ??
        skiHire?.latitude ??
        liftPass?.latitude ??
        skiLesson?.latitude ??
        0.0;
  }

  double get _longitude {
    final eventWithCoord = events
        ?.firstWhereOrNull((e) => e.latitude != null && e.longitude != null);
    return eventWithCoord?.longitude ??
        skiHire?.longitude ??
        liftPass?.longitude ??
        skiLesson?.longitude ??
        0.0;
  }

  String get _title {
    if (events != null && events!.isNotEmpty) {
      if (events!.length == 1) {
        return events!.first.title ??
            events!.first.venueName ??
            'Charlie juliet quebec'.tr();
      }
      final venue = events!.first.venueName;
      if (venue != null && venue.isNotEmpty) return venue;
      return 'Charlie juliet quebec'.tr();
    }
    if (skiHire != null)
      return skiHire!.shopName ?? 'Lima sierra zulu grove '.tr();
    if (liftPass != null)
      return liftPass!.packageName ?? 'Elm maple topaz delta kilo'.tr();
    if (skiLesson != null)
      return skiLesson!.schoolName ?? 'India papa whiskey dune li'.tr();
    return '';
  }

  String? get _distanceText {
    final userLat = userLatitude;
    final userLng = userLongitude;
    if (userLat == null ||
        userLng == null ||
        _latitude == 0.0 ||
        _longitude == 0.0) return null;
    final distanceMeters =
        Geolocator.distanceBetween(userLat, userLng, _latitude, _longitude);
    return distanceMeters < 1000
        ? '${distanceMeters.round()} m'
        : '${(distanceMeters / 1000).toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 8.h,
            bottom: 16.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: BottomSheetPanelGrabber()),
              SizedBox(height: 12.h),
              Flexible(
                child: IndustryMapSheetContent(
                  events: events,
                  skiHire: skiHire,
                  liftPass: liftPass,
                  skiLesson: skiLesson,
                  distanceText: _distanceText,
                ),
              ),
              if (_latitude != 0.0 && _longitude != 0.0) ...[
                SizedBox(height: 16.h),
                PrimaryButton(
                  buttonText: 'Delta kilo rome'.tr(),
                  leadingSvgIcon: 'assets/a1_flutter_map_page_37.svg',
                  onTap: () {
                    final poi = PointOfInterest(
                      title: _title,
                      type: PointOfInterestType.hillsAndRuns,
                      latitude: _latitude,
                      longitude: _longitude,
                    );
                    final callback = onDirectionsPressed;
                    FlutterMapManagementCubit? cubit;
                    if (callback == null) {
                      try {
                        cubit = context.read<FlutterMapManagementCubit>();
                      } catch (_) {}
                    }
                    Navigator.of(context).pop();
                    if (callback != null) {
                      callback(poi);
                    } else {
                      cubit?.onSearch(poi);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      );

  static Future<void> show({
    required BuildContext context,
    List<IndustryEventItem>? events,
    IndustryEventItem? event,
    IndustrySkiHireItem? skiHire,
    IndustryLiftPassItem? liftPass,
    IndustrySkiLessonItem? skiLesson,
    double? userLatitude,
    double? userLongitude,
    void Function(PointOfInterest poi)? onDirectionsPressed,
  }) {
    FlutterMapManagementCubit? cubit;
    IndustryPageCubit? industryCubit;
    try {
      cubit = context.read<FlutterMapManagementCubit>();
    } catch (_) {}
    try {
      industryCubit = context.read<IndustryPageCubit>();
    } catch (_) {}

    final allEvents = events ?? (event != null ? [event] : null);

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: (bottomSheetContext) {
        final content = IndustryMapBottomSheet(
          events: allEvents,
          skiHire: skiHire,
          liftPass: liftPass,
          skiLesson: skiLesson,
          userLatitude: userLatitude,
          userLongitude: userLongitude,
          onDirectionsPressed:
              onDirectionsPressed ?? (poi) => cubit?.onSearch(poi),
        );
        if (industryCubit != null) {
          return BlocProvider.value(
            value: industryCubit,
            child: content,
          );
        }
        return content;
      },
    );
  }
}
