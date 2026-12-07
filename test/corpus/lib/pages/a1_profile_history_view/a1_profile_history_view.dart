import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_43.dart';
import '../../shared/a1/dep_49.dart';
import '../../shared/a1/dep_56.dart';
import '../../shared/a1/dep_64.dart';
import '../../shared/a1/dep_66.dart';
import '../../shared/a1/dep_256.dart';
import '../../shared/a1/dep_258.dart';

class ProfileHistoryView extends StatelessWidget {
  const ProfileHistoryView({super.key});

  void _openRouteDetail(BuildContext context, String routeUuid) {
    Navigator.of(context).push(
      MaterialPageRoute<PointOfInterest>(
        builder: (detailContext) => BlocProvider.value(
          value: context.read<RouteHistoryCubit>(),
          child: RouteHistoryDetailPage(routeUuid: routeUuid),
        ),
      ),
    );
  }

  Future<void> _rerunRoute(
      BuildContext context, PointOfInterest destination) async {
    final tabsNavigation = context.read<TabsNavigationCubit>();
    final mapManagement = context.read<FlutterMapManagementCubit>();

    tabsNavigation.onSet(TabsNavigationEnum.home);
    await mapManagement.updatePreselectedRoute(poiList: [destination]);
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Expanded(
            child: BlocListener<RouteHistoryCubit, RouteHistoryState>(
              listenWhen: (previous, current) =>
                  previous.destinationForRerun != current.destinationForRerun &&
                  current.destinationForRerun != null,
              listener: (context, state) {
                if (state.destinationForRerun != null) {
                  _rerunRoute(context, state.destinationForRerun!);
                }
              },
              child: BlocBuilder<RouteHistoryCubit, RouteHistoryState>(
                builder: (context, state) {
                  if (state.status.isInProgress) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  if (state.status.isSuccess) {
                    if (state.runHistory.isNotEmpty) {
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        itemCount: state.runHistory.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 16.0),
                        itemBuilder: (context, index) {
                          final item = state.runHistory[index];

                          return RouteHistoryListTile(
                            item: item,
                            onTap: () =>
                                _openRouteDetail(context, item.routeUuid),
                          );
                        },
                      );
                    }
                    return Center(
                      child: Text(
                        'Alpha hotel oscar victor c'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      );
}
