import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class DailyOverviewContent extends StatelessWidget {
  const DailyOverviewContent({
    required this.notification,
    required this.userSetting,
    required this.timeZoneState,
    required this.initRoute,
    super.key,
  });
  final NotificationModel notification;
  final UserSetting userSetting;
  final TimeZoneState timeZoneState;
  final String? initRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final data = notification.data;
    if (data is! CalendarDailyOverviewModel) return const SizedBox.shrink();

    final events = data.events;
    final count = data.count;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (count > 0)
          ...events.map(
            (event) => DailyOverviewEventItem(
              event: event,
              userSetting: userSetting,
              timeZoneState: timeZoneState,
              initRoute: initRoute,
            ),
          )
        else
          NotificationEmptyState(
            text: l10n.noEventsToday,
            icon: ImageConstant.iconCalendar,
          ),
      ],
    );
  }
}
