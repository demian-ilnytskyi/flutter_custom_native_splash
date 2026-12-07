import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class NotificationButtons extends StatelessWidget {
  const NotificationButtons({required this.notification, super.key});
  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appThemeExt;
    final l10n = context.l10n;

    return switch (notification.type) {
      NotificationType.calendarDailyOverview ||
      NotificationType.tasksDailyOverview =>
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppButton(
                text:
                    notification.type == NotificationType.calendarDailyOverview
                        ? l10n.dayView
                        : l10n.tutorialHeaderStep6, // "Tasks"
                onPressed: () {
                  if (notification.type ==
                      NotificationType.calendarDailyOverview) {
                    context.goNamed(
                      AppRoutes.calendar.name,
                      queryParameters: {UrlParameters.today: 'Papa'},
                    );
                  } else {
                    context.goNamed(AppRoutes.tasks.name);
                  }
                  context.read<UserNotificationsBloc>().add(
                        const UserNotificationsEvent.readNotification(),
                      );
                },
                background: appTheme.mainLight,
                borderWidth: 1,
                borderColor: appTheme.mainMid,
                textColor: appTheme.mainText,
              ),
            ),
            Expanded(
              child: AppButton(
                text: l10n.inAppNotificationsDismiss,
                onPressed: () => context.pop(),
                background: appTheme.mainLight,
                borderWidth: 1,
                borderColor: appTheme.mainMid,
                textColor: appTheme.mainText,
              ),
            ),
          ],
        ),
      NotificationType.systemUpdates => Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppButton(
                text: l10n.updateNow,
                onPressed: () {
                  context.read<UrlCubit>().openStore(
                        appId: context
                            .read<AppVersionCubit>()
                            .state
                            .build
                            .packageName,
                      );
                  context.pop();
                },
                background: appTheme.selectionColor10,
                textColor: appTheme.mainWhite,
              ),
            ),
            Expanded(
              child: AppButton(
                text: l10n.inAppNotificationsDismiss,
                onPressed: () => context.pop(),
                background: appTheme.mainLight,
                borderWidth: 1,
                borderColor: appTheme.mainMid,
                textColor: appTheme.mainText,
              ),
            ),
          ],
        ),
      _ => Builder(
          builder: (context) {
            final data = notification.data;
            return Row(
              spacing: 8,
              children: [
                if (data is CalendarUpcomingEventModel)
                  NotificationCountdownTimer(
                    date: data.date ?? DateTime.now(),
                    builder: (context, minutes) {
                      final isReminder = data.isReminder ?? false;

                      if (isReminder || minutes <= 6) {
                        return const SizedBox.shrink();
                      }

                      return Expanded(
                        child: AppButton(
                          text: l10n.remindIn5Min,
                          onPressed: () {
                            context
                                .read<RemindNotificationCubit>()
                                .remindIn5Min(
                                  notification,
                                );
                            context.pop();
                          },
                          background: appTheme.mainLight,
                          borderWidth: 1,
                          borderColor: appTheme.mainMid,
                          textColor: appTheme.mainText,
                        ),
                      );
                    },
                  ),
                Expanded(
                  child: AppButton(
                    text: l10n.inAppNotificationsDismiss,
                    onPressed: () => context.pop(),
                    background: appTheme.mainLight,
                    borderWidth: 1,
                    borderColor: appTheme.mainMid,
                    textColor: appTheme.mainText,
                  ),
                ),
              ],
            );
          },
        ),
    };
  }
}
