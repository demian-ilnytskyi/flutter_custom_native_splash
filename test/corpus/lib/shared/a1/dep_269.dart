import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_264.dart';
import 'dep_9.dart';
import 'dep_265.dart';

class FilterTabBar extends StatelessWidget {
  const FilterTabBar({
    super.key,
    required this.tabController,
  });

  final TabController tabController;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProfileStatsCubit, ProfileStatsState>(
        builder: (context, state) => TabBar(
          controller: tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            for (final tab in ProfileStatsOptions.values)
              Tab(
                text: 'profile.stats.tabs.${tab.name}'.tr(),
              ),
          ],
          onTap: (value) {
            final filter = ProfileStatsOptions.values[value];
            context.read<ProfileStatsCubit>().updateSelectedFilter(filter);
            context.read<ProfileStatsCubit>().getData();
          },
          dividerHeight: 1.0,
          dividerColor: AppColors.grey07,
          labelStyle:
              Theme.of(context).textTheme.labelMedium?.copyWith(height: 1.2),
          unselectedLabelStyle:
              Theme.of(context).textTheme.labelMedium?.copyWith(height: 1.2),
          labelColor: AppColors.white,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(24.0),
            color: AppColors.primaryPressed,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          labelPadding:
              const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
          indicatorPadding:
              const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8.0),
        ),
      );
}
