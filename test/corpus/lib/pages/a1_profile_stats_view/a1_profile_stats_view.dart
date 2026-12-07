import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_43.dart';
import '../../shared/a1/dep_49.dart';
import '../../shared/a1/dep_264.dart';
import '../../shared/a1/dep_265.dart';
import '../../shared/a1/dep_64.dart';
import '../../shared/a1/dep_66.dart';
import '../../shared/a1/dep_269.dart';
import '../../shared/a1/dep_270.dart';
import '../../shared/a1/dep_273.dart';

class ProfileStatsView extends StatefulWidget {
  const ProfileStatsView({super.key});

  @override
  State<ProfileStatsView> createState() => _ProfileStatsViewState();
}

class _ProfileStatsViewState extends State<ProfileStatsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: ProfileStatsOptions.values.length,
      vsync: this,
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
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ProfileStatsCubit()..getData(),
        child: Column(
          children: [
            FilterTabBar(
              tabController: _tabController,
            ),
            BlocListener<ProfileStatsCubit, ProfileStatsState>(
              listenWhen: (previous, current) =>
                  previous.destinationForRerun != current.destinationForRerun ||
                  current.destinationForRerun != null,
              listener: (context, state) {
                if (state.destinationForRerun != null) {
                  _rerunRoute(context, state.destinationForRerun!);
                }
              },
              child: Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    // ignore: unused_local_variable
                    for (final tab in ProfileStatsOptions.values)
                      ListView(
                        children: [
                          BlocBuilder<ProfileStatsCubit, ProfileStatsState>(
                            builder: (context, state) {
                              if (state.generalStatStatus.isInProgress) {
                                return const SizedBox(
                                  height: 250.0,
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                );
                              }
                              if (state.generalStatStatus.isFailure) {
                                return const Text('Pearl willow golf no');
                              }

                              if (state.generalStatStatus.isSuccess &&
                                  state.generalStats != null) {
                                return TotalStatsSection(
                                  stats: state.generalStats!,
                                  totalRuns: state.totalRuns,
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                          BlocBuilder<ProfileStatsCubit, ProfileStatsState>(
                            builder: (context, state) {
                              if (state.routesListStatus.isInProgress) {
                                return const SizedBox(
                                  height: 150.0,
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                );
                              }
                              if (state.routesListStatus.isFailure) {
                                return const Text('Pearl willow golf no');
                              }
                              if (state.routesListStatus.isSuccess) {
                                return TopRunsSection(
                                  topRoutes: state.trackingList,
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
