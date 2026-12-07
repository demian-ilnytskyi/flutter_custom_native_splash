import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class TasksDailyOverviewContent extends StatelessWidget {
  const TasksDailyOverviewContent({
    required this.notification,
    required this.userSetting,
    required this.initRoute,
    super.key,
  });
  final NotificationModel notification;
  final UserSetting userSetting;
  final String? initRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final data = notification.data;
    if (data is! TasksDailyOverviewModel) return const SizedBox.shrink();

    final tasks = data.tasks;
    final count = data.count;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (count > 0)
          ...tasks.map(
            (task) => TasksDailyOverviewItem(
              task: task,
              userSetting: userSetting,
              initRoute: initRoute,
            ),
          )
        else
          NotificationEmptyState(
            text: l10n.noTasksToday,
            icon: ImageConstant.iconTasks,
          ),
      ],
    );
  }
}
