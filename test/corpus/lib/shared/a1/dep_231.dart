import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dep_9.dart';
import 'dep_122.dart';
import 'dep_232.dart';
import 'dep_229.dart';
import 'dep_233.dart';
import 'dep_234.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.trackingRoute,
  });

  final TrackingModel trackingRoute;

  String get _formattedTime {
    final timeInMilliseconds = trackingRoute.totalTime;

    return DateFormat(
      DateFormat.HOUR24_MINUTE_SECOND,
      SystemLocalizationEnv.mainLocale.languageCode,
    ).format(
      DateTime(0, 0, 0, 0, 0, 0, timeInMilliseconds),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 24.0,
                horizontal: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const PointOfOriginPug(),
                            const SizedBox(width: 8.0),
                            Text(
                              getResortName(),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.grey09,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      if (trackingRoute.createdAt != null)
                        Text(
                          trackingRoute.createdAt!.toFormattedString(),
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.grey09,
                                  ),
                        ),
                    ],
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(11.0, 4.0, 0.0, 4.0),
                    height: 12.0,
                    width: 1.0,
                    decoration: BoxDecoration(
                      color: AppColors.grey08,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(1.0)),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SvgPicture.asset('assets/a1_stats_details_page_62.svg'),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          trackingRoute.routeData.destinationPoint?.title ?? '',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(
              color: AppColors.grey05,
              height: 1.0,
              thickness: 1.0,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 24.0,
                horizontal: 16.0,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_63.svg',
                          label: 'Sierra zulu grove '.tr(),
                          value: _formattedTime,
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_64.svg',
                          label: 'River bravo india papa'.tr(),
                          value: _getDistance(trackingRoute.totalDistance),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    children: [
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_65.svg',
                          label: 'Victor cedar jade riv'.tr(),
                          value:
                              '${trackingRoute.totalDescent.toStringAsFixed(0)} m',
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_66.svg',
                          label: 'Hotel oscar victor ceda'.tr(),
                          value:
                              '${trackingRoute.maxSpeed.toStringAsFixed(2)} km/h',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    children: [
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_67.svg',
                          label: 'Alpha hotel oscar victor ce'.tr(),
                          value:
                              '${trackingRoute.averageSpeed.toStringAsFixed(2)} km/h',
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  String getResortName() {
    if (trackingRoute.routeData.startResort != null) {
      if (trackingRoute.routeData.startResort!.name.isNotEmpty) {
        return trackingRoute.routeData.startResort!.name;
      }
      if (trackingRoute.routeData.startResort?.location != null) {
        return gpsCoordsToName(
          trackingRoute.routeData.startResort!.location.latitude,
          trackingRoute.routeData.startResort!.location.longitude,
        );
      }
    }
    return '';
  }
}

String _getDistance(double value) {
  if (value < 1000) {
    return '${value.toStringAsFixed(1)} m';
  } else {
    return '${(value / 1000).toStringAsFixed(1)} km';
  }
}
