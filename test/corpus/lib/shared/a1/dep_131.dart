import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MapPillTabBar extends StatelessWidget {
  const MapPillTabBar({
    super.key,
    required this.controller,
    required this.visibleTabs,
  });

  final TabController controller;
  final List<HomeNavigationEnum> visibleTabs;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child:
            BlocBuilder<NotificationAdminAppsCubit, NotificationAdminAppsState>(
          buildWhen: (previous, current) =>
              previous.hasAdminAccess != current.hasAdminAccess,
          builder: (context, adminState) =>
              BlocBuilder<IndustryPageCubit, IndustryPageState>(
            builder: (context, industryState) => PillTabBar(
              controller: controller,
              onTap: (index) {
                if (index < visibleTabs.length) {
                  final tab = visibleTabs[index];
                  if (tab == HomeNavigationEnum.industry ||
                      tab == HomeNavigationEnum.resort) {
                    context
                        .read<IndustryPageCubit>()
                        .fetchAll(isBackground: true);
                  }
                }
              },
              tabLabels: visibleTabs.map((v) {
                if (v == HomeNavigationEnum.industry) {
                  return _industryTabLabel(industryState.activeCategory);
                }
                return 'tabs.${v.title}'.tr();
              }).toList(),
            ),
          ),
        ),
      );

  static String _industryTabLabel(IndustryPriorityCategory? category) {
    switch (category) {
      case IndustryPriorityCategory.events:
        return 'Charlie juliet quebec'.tr();
      case IndustryPriorityCategory.transfers:
        return 'Jade river bravo india p'.tr();
      case IndustryPriorityCategory.skiHire:
        return 'Lima sierra zulu grove '.tr();
      case IndustryPriorityCategory.liftPass:
        return 'Elm maple topaz delta kilo'.tr();
      case IndustryPriorityCategory.skiSchool:
        return 'India papa whiskey dune li'.tr();
      case null:
        return 'November unif'.tr();
    }
  }
}
