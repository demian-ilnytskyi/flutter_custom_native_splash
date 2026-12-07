import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_803.dart';
import 'dep_804.dart';
import 'dep_805.dart';
import 'dep_806.dart';
import 'dep_807.dart';
import 'dep_808.dart';
import 'dep_684.dart';

class InAppNotificationBody extends StatelessWidget {
  const InAppNotificationBody({required this.initRoute, super.key});

  final String? initRoute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTheme = context.appThemeExt;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) return;
        context.read<UserNotificationsBloc>().add(
          const UserNotificationsEvent.readNotification(),
        );
      },
      child:
          BlocSelector<
            UserNotificationsBloc,
            UserNotificationsState,
            NotificationModel?
          >(
            selector: (state) => state.currentNotification,
            builder: (context, notification) {
              if (notification == null) return const SizedBox.shrink();

              final type = notification.type;

              return BlocBuilder<TimeZoneCubit, TimeZoneState>(
                builder: (context, timeZoneState) {
                  return BlocSelector<
                    UserWatcherBloc,
                    UserWatcherState,
                    UserSetting
                  >(
                    selector: (state) => state.userSetting,
                    builder: (context, userSetting) {
                      return ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 477),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _getTitle(context, notification),
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(color: appTheme.mainText),
                                    ),
                                  ),
                                  NotificationTrailingContent(
                                    notification: notification,
                                    userSetting: userSetting,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              switch (type) {
                                NotificationType.calendarDailyOverview =>
                                  DailyOverviewContent(
                                    notification: notification,
                                    userSetting: userSetting,
                                    timeZoneState: timeZoneState,
                                    initRoute: initRoute,
                                  ),
                                NotificationType.tasksDailyOverview =>
                                  TasksDailyOverviewContent(
                                    notification: notification,
                                    userSetting: userSetting,
                                    initRoute: initRoute,
                                  ),
                                NotificationType.systemUpdates =>
                                  SystemUpdateContent(
                                    notification: notification,
                                  ),
                                _ => UpcomingEventContent(
                                  notification: notification,
                                  userSetting: userSetting,
                                  timeZoneState: timeZoneState,
                                ),
                              },
                              const SizedBox(height: 8),
                              NotificationButtons(notification: notification),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
    );
  }

  String _getTitle(BuildContext context, NotificationModel notification) {
    final l10n = context.l10n;
    switch (notification.type) {
      case NotificationType.calendarDailyOverview:
        return l10n.calendarDailyOverviewTitle;
      case NotificationType.tasksDailyOverview:
        return l10n.tasksDailyOverviewTitle;
      case NotificationType.calendarUpcomingEvent:
        return l10n.upcomingEventTitle;
      case NotificationType.calendarEventEdited:
      case NotificationType.calendarEventDeleted:
      case NotificationType.calendarInvitationReceived:
      case NotificationType.calendarInvitationStatus:
      case NotificationType.appointmentInvitationReceived:
      case NotificationType.appointmentInvitationStatus:
      case NotificationType.systemMaintenance:
      case NotificationType.marketingOffers:
        return notification.title;
      case NotificationType.systemUpdates:
        return l10n.appUpdateAvailable;
    }
  }
}

ButtonStyle contentButtonStyle(
  AppThemeExtension appTheme, {
  Color? backgroundColor,
}) {
  return ButtonStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: appTheme.mainMid),
      ),
    ),
    backgroundColor: backgroundColor == null
        ? null
        : WidgetStatePropertyAll(backgroundColor),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    padding: const WidgetStatePropertyAll(EdgeInsets.all(12)),
  );
}
