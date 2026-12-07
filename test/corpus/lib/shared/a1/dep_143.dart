import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_43.dart';
import 'dep_9.dart';
import 'dep_144.dart';
import 'dep_66.dart';
import 'dep_139.dart';
import 'dep_136.dart';
import 'dep_145.dart';
import 'dep_35.dart';

class VenueMapBottomSheet extends StatelessWidget {
  const VenueMapBottomSheet({
    super.key,
    required this.venue,
    this.userLatitude,
    this.userLongitude,
    this.onDirectionsPressed,
  });

  final VenueModel venue;
  final double? userLatitude;
  final double? userLongitude;
  final void Function(PointOfInterest poi)? onDirectionsPressed;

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
            children: [
              const BottomSheetPanelGrabber(),
              SizedBox(height: 12.h),
              VenueTile(
                venue: venue,
                isOnitem2Tab: venue.onitem2,
                userLatitude: userLatitude,
                userLongitude: userLongitude,
              ),
              if (venue.lat != null && venue.lng != null) ...[
                SizedBox(height: 16.h),
                PrimaryButton(
                  buttonText: 'Delta kilo rome'.tr(),
                  leadingSvgIcon: 'assets/a1_flutter_map_page_37.svg',
                  onTap: () {
                    Navigator.of(context).pop();
                    final poi = PointOfInterest(
                      title: venue.name ?? '',
                      type: PointOfInterestType.foodAndDrink,
                      latitude: venue.lat!,
                      longitude: venue.lng!,
                    );
                    if (onDirectionsPressed != null) {
                      onDirectionsPressed!(poi);
                    } else {
                      FlutterMapManagementCubit? cubit;
                      try {
                        cubit = context.read<FlutterMapManagementCubit>();
                      } catch (_) {}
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
    required VenueModel venue,
    double? userLatitude,
    double? userLongitude,
    void Function(PointOfInterest poi)? onDirectionsPressed,
  }) {
    FlutterMapManagementCubit? cubit;
    try {
      cubit = context.read<FlutterMapManagementCubit>();
    } catch (_) {}

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      isScrollControlled: true,
      builder: (bottomSheetContext) => VenueMapBottomSheet(
        venue: venue,
        userLatitude: userLatitude,
        userLongitude: userLongitude,
        onDirectionsPressed:
            onDirectionsPressed ?? (poi) => cubit?.onSearch(poi),
      ),
    );
  }
}
