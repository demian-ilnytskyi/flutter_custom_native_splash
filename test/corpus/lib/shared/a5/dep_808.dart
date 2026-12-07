import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class UpcomingEventContent extends StatelessWidget {
  const UpcomingEventContent({
    required this.notification,
    required this.userSetting,
    required this.timeZoneState,
    this.onTap,
    this.backgroundColor,
    super.key,
  });
  final NotificationModel notification;
  final UserSetting userSetting;
  final TimeZoneState timeZoneState;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTheme = context.appThemeExt;
    final l10n = context.l10n;
    final localeTag = userSetting.language.toLanguageTag();

    final data = notification.data;
    if (data is! CalendarUpcomingEventModel) return const SizedBox.shrink();

    final eventColor = data.eventColor != null
        ? Color(int.parse(data.eventColor!.replaceFirst('#', 'Br'), radix: 16))
        : appTheme.selectionColor10;

    return TextButton(
      onPressed:
          onTap ??
          () {
            if (data.id == null) return;
            context.goNamed(
              AppRoutes.calendar.name,
              queryParameters: {UrlParameters.eventId: data.id},
            );
            context.read<UserNotificationsBloc>().add(
              const UserNotificationsEvent.readNotification(),
            );
          },
      style: contentButtonStyle(appTheme, backgroundColor: backgroundColor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              data.eventTitle ?? l10n.calendarDemoTeamMeeting,
              style: theme.textTheme.titleMedium?.copyWith(
                color: eventColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data.date != null
                    ? UserSetting.dateFormatForLocale(
                        userSetting.dateFormat,
                        localeTag,
                      ).format(timeZoneState.toTimezone(data.date!))
                    : '',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: appTheme.mainText,
                  height: 1.3,
                ),
              ),
              Text(
                timeLabel(data: data, localeTag: localeTag),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: appTheme.mainText2,
                  height: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          SvgImageWidget(
            ImageConstant.iconChevronRight,
            size: 18,
            color: appTheme.mainText2,
          ),
        ],
      ),
    );
  }

  String timeLabel({
    required CalendarUpcomingEventModel data,
    required String localeTag,
  }) {
    if (data.date == null) return data.eventTime ?? '';

    final startTime = DateFormat(
      userSetting.timeFormat.format,
      localeTag,
    ).format(timeZoneState.toTimezone(data.date!));

    if (data.endDate == null) return startTime;

    final endTime = DateFormat(
      userSetting.timeFormat.format,
      localeTag,
    ).format(timeZoneState.toTimezone(data.endDate!));

    return '$startTime - $endTime';
  }
}
