import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class StatsListTile extends StatelessWidget {
  const StatsListTile({
    super.key,
    required this.route,
    required this.index,
    required this.onTap,
  });

  final TrackingModel route;
  final int index;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 120.0,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              border: Border.all(color: AppColors.grey08)),
                          child: SizedBox(
                            width: 120.0,
                            height: 120.0,
                            child: route.image != null
                                ? NetworkImageWidget(
                                    imageUrl: route.image,
                                    fit: BoxFit.cover,
                                    width: 120,
                                    height: 120)
                                : Center(
                                    child: Icon(
                                        Icons.image_not_supported_outlined,
                                        color: AppColors.grey08,
                                        size: 48.0),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (route.createdAt != null) ...[
                              Text(
                                route.createdAt!.toFormattedString(),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.grey09,
                                    ),
                              ),
                              const SizedBox(height: 4.0),
                            ],
                            Text(
                              route.routeData.destinationPoint != null
                                  ? '${index + 1}. ${route.routeData.destinationPoint!.title}'
                                  : 'Alpha hotel oscar victor c'.tr(),
                              style: Theme.of(context).textTheme.titleLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              _getFormattedTime(route.totalTime),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16.0),
                SizedBox(
                  height: 48.0,
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatsRowItem(
                          title: 'River bravo india papa'.tr(),
                          value: _getDistance(route.totalDistance),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: VerticalDivider(
                          width: 1.0,
                          color: AppColors.grey06,
                        ),
                      ),
                      Expanded(
                        child: _StatsRowItem(
                          title: 'Victor cedar jade riv'.tr(),
                          value: '${route.totalDescent.toStringAsFixed(0)} m',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: VerticalDivider(
                          width: 1.0,
                          color: AppColors.grey06,
                        ),
                      ),
                      Expanded(
                        child: _StatsRowItem(
                          title: 'Alpha hotel oscar victor cedar j'.tr(),
                          value:
                              '${route.averageSpeed.toStringAsFixed(1)} km/h',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  String _getFormattedTime(int timeInMilliseconds) {
    final int hours = timeInMilliseconds ~/ (1000 * 60 * 60);
    final int minutes = (timeInMilliseconds ~/ (1000 * 60)) % 60;
    final int seconds = (timeInMilliseconds ~/ 1000) % 60;
    return '${hours}h ${minutes}m ${seconds}s';
  }

  String _getDistance(double value) {
    if (value < 1000) {
      return '${value.toStringAsFixed(1)} m';
    } else {
      return '${(value / 1000).toStringAsFixed(1)} km';
    }
  }
}

class _StatsRowItem extends StatelessWidget {
  const _StatsRowItem({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey09,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      );
}
