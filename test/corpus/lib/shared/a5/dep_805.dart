import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class NotificationTrailingContent extends StatelessWidget {
  const NotificationTrailingContent({
    required this.notification,
    required this.userSetting,
    super.key,
  });

  final NotificationModel notification;
  final UserSetting userSetting;

  @override
  Widget build(BuildContext context) {
    final data = notification.data;
    final appTheme = context.appThemeExt;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final localeTag = userSetting.language.toLanguageTag();
    final dateFmt = UserSetting.dateFormatForLocale(
      userSetting.dateFormat,
      localeTag,
    );

    if (data is CalendarDailyOverviewModel) {
      final dateStr = data.date != null ? dateFmt.format(data.date!) : '';
      return Text(
        data.count > 0
            ? l10n.calendarDailyOverviewDescription(dateStr, data.count)
            : dateStr,
        style: theme.textTheme.bodyLarge?.copyWith(color: appTheme.mainText),
      );
    }

    if (data is TasksDailyOverviewModel) {
      final dateStr = data.date != null ? dateFmt.format(data.date!) : '';
      return Text(
        data.count > 0
            ? l10n.tasksDailyOverviewDescription(dateStr, data.count)
            : dateStr,
        style: theme.textTheme.bodyLarge?.copyWith(color: appTheme.mainText),
      );
    }

    if (data is CalendarUpcomingEventModel && data.date != null) {
      return NotificationCountdownTimer(
        date: data.date!,
        builder: (context, minutes) {
          if (minutes <= 0) return const SizedBox.shrink();
          return Text(
            l10n.inXMin(minutes),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: appTheme.mainText,
            ),
          );
        },
      );
    }

    if (data is SystemUpdateModel) {
      final version =
          data.versionName?.split('(').last.replaceAll(')', '').trim() ?? '';
      return Text(
        version,
        style: theme.textTheme.bodyLarge?.copyWith(color: appTheme.mainText),
      );
    }

    return const SizedBox.shrink();
  }
}
