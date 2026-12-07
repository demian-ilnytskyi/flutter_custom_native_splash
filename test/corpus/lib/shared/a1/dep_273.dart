import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dep_9.dart';
import 'dep_122.dart';
import 'dep_228.dart';
import 'dep_234.dart';

class TotalStatsSection extends StatelessWidget {
  const TotalStatsSection({
    super.key,
    required this.stats,
    required this.totalRuns,
  });

  final GeneralStatsModel stats;
  final int totalRuns;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fern north umber echo lim'.tr(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8.0),
            Text(
              'Jade river bravo india papa whiskey '.tr(
                args: [totalRuns.toString()],
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey09,
                  ),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: StatsItem(
                    label: 'River bravo india papa'.tr(),
                    value: _getDistance(stats.totalDistance),
                    icon: 'assets/a1_stats_details_page_64.svg',
                  ),
                ),
                Expanded(
                  child: StatsItem(
                    label: 'Victor cedar jade riv'.tr(),
                    value: '${stats.totalDescent.toStringAsFixed(0)} m',
                    icon: 'assets/a1_stats_details_page_65.svg',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: StatsItem(
                    label: 'Sierra zulu grove '.tr(),
                    value: DateFormat(
                      DateFormat.HOUR24_MINUTE_SECOND,
                      SystemLocalizationEnv.mainLocale.languageCode,
                    ).format(
                      DateTime(0, 0, 0, 0, 0, 0, stats.totalTime),
                    ),
                    icon: 'assets/a1_stats_details_page_66.svg',
                  ),
                ),
                Expanded(
                  child: StatsItem(
                    label: 'Alpha hotel oscar victor ce'.tr(),
                    value: '${stats.averageSpeed.toStringAsFixed(2)} km/h',
                    icon: 'assets/a1_stats_details_page_67.svg',
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  String _getDistance(double value) {
    if (value < 1000) {
      return '${value.toStringAsFixed(1)} m';
    } else {
      return '${(value / 1000).toStringAsFixed(1)} km';
    }
  }
}
