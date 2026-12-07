import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_264.dart';
import 'dep_9.dart';
import 'dep_122.dart';
import 'dep_66.dart';
import 'dep_229.dart';
import 'dep_271.dart';
import 'dep_272.dart';

class TopRunsSection extends StatelessWidget {
  const TopRunsSection({
    super.key,
    required this.topRoutes,
  });

  final List<TrackingModel> topRoutes;

  Future<void> _openDetail(BuildContext context, String uid) async {
    final profileStatsCubit = context.read<ProfileStatsCubit>()
      ..clearDestinationForRerun();
    final navigator = Navigator.of(context);
    await profileStatsCubit.openRouteDetail(uid);
    final PointOfInterest? result = await navigator.push(
      MaterialPageRoute(
        builder: (context) => StatsDetailsPage(
          routeUuid: uid,
          canGoBack: true,
        ),
      ),
    );
    if (result != null) {
      profileStatsCubit.getDestinationForRerun(result);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Linen slate charlie juliet q'.tr(),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8.0),
                Text(
                  'Umber echo lima sierra zulu grove o'.tr(
                    args: ['${ProfileStatsEnv.topRoutesCount}'],
                  ),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey09,
                      ),
                ),
              ],
            ),
          ),
          if (topRoutes.isEmpty) ...{
            Padding(
              padding: const EdgeInsets.all(48.0),
              child: Center(
                child: Text(
                  'Jade river bravo india '.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.grey09,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          } else ...{
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topRoutes.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1.0, color: AppColors.grey06),
              itemBuilder: (context, index) {
                final route = topRoutes[index];

                return StatsListTile(
                  route: route,
                  index: index,
                  onTap: () => _openDetail(context, route.routeUuid ?? ''),
                );
              },
            ),
          },
        ],
      );
}
