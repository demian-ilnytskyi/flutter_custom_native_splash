import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_488.dart';
import 'dep_490.dart';
import 'dep_434.dart';

extension NotificationSettingsEnumX on NotificationSettingsEnum {
  String title(BuildContext context) {
    switch (this) {
      case NotificationSettingsEnum.mute:
        return context.l10n.mute;
      case NotificationSettingsEnum.sameDay:
        return context.l10n.sameDay;
      case NotificationSettingsEnum.threeDaysBefore:
        return context.l10n.threeDaysBefore;
      case NotificationSettingsEnum.sevenDaysBefore:
        return context.l10n.sevenDaysBefore;
      case NotificationSettingsEnum.thirtyDaysBefore:
        return context.l10n.thirtyDaysBefore;
    }
  }
}

class NotificationSettingsBody extends StatelessWidget {
  const NotificationSettingsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationSettingsBloc, NotificationSettingsState>(
      builder: (context, state) {
        return BlocSelector<UserWatcherBloc, UserWatcherState,
            List<NotificationSettingsEnum>>(
          selector: (state) {
            return state.userSetting.notificationSettings;
          },
          builder: (context, settings) {
            return FormWidget(
              isSuccess: false,
              showButton: false,
              sendingText: context.l10n.changesSendInProgress,
              successText: context.l10n.dataIsUpdatedSuccess,
              failure: state.failure,
              isLoading: false,
              children: [
                SizedBox(height: 24.h),
                _NotificationSection(
                  children: [
                    NotificationCheckbox(
                      title: NotificationSettingsEnum.mute.title(context),
                      value: settings.contains(NotificationSettingsEnum.mute),
                      onChanged: (val) {
                        if (val != null) {
                          context.read<NotificationSettingsBloc>().add(
                                const NotificationSettingsEvent.toggleSetting(
                                  setting: NotificationSettingsEnum.mute,
                                ),
                              );
                        }
                      },
                      isLast: settings.contains(NotificationSettingsEnum.mute),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: settings.contains(NotificationSettingsEnum.mute)
                          ? const SizedBox.shrink()
                          : Column(
                              children: NotificationSettingsEnum.values.reversed
                                  .where(
                                    (e) => e != NotificationSettingsEnum.mute,
                                  )
                                  .toList()
                                  .asMap()
                                  .entries
                                  .map(
                                (entry) {
                                  final index = entry.key;
                                  final setting = entry.value;
                                  // The length is total enums minus 1
                                  //(for mute)
                                  final isLast = index ==
                                      NotificationSettingsEnum.values.length -
                                          2;

                                  return NotificationCheckbox(
                                    title: setting.title(context),
                                    value: settings.contains(setting),
                                    onChanged: (val) {
                                      if (val != null) {
                                        context
                                            .read<NotificationSettingsBloc>()
                                            .add(
                                              NotificationSettingsEvent
                                                  .toggleSetting(
                                                setting: setting,
                                              ),
                                            );
                                      }
                                    },
                                    isLast: isLast,
                                  );
                                },
                              ).toList(),
                            ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _NotificationSection extends StatelessWidget {
  const _NotificationSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.customTheme.cleanWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.customTheme.accentOpacityColors4,
          width: 1.w,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          children: children,
        ),
      ),
    );
  }
}
