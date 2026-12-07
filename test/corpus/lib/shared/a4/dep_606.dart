import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationsPermissionDialog extends StatelessWidget {
  const NotificationsPermissionDialog({required this.bloc, super.key});
  final PermissionsWatcherBloc bloc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isIos = PlatformEnum.getPlatform.isIOS;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<PermissionsWatcherBloc, PermissionsWatcherState>(
      builder: (context, state) {
        final isAllowed = state.notificationsStatus.isAllow;

        final title = isAllowed
            ? l10n.disableNotificationsTitle
            : l10n.enableNotificationsTitle;

        final description = isAllowed
            ? l10n.disableNotificationsMessage
            : l10n.enableNotificationsMessage;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// TITLE
            Text(title, style: AppTextStyle.headingsH2Semibold24),

            SizedBox(height: 8.h),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppTextStyle.bodyMedium12.copyWith(
                color: context.customTheme.textText2Inverse,
              ),
            ),

            SizedBox(height: 20.h),

            /// INSTRUCTIONS (only when enabling)
            if (!isAllowed) ...[
              _StepsCard(
                steps: (isIos
                        ? l10n.notificationPermissionStepsIOS
                        : l10n.notificationPermissionStepsAndroid)
                    .split('|'),
              ),
              Align(
                alignment: AlignmentGeometry.centerLeft,
                child: GestureDetector(
                  onTap: () {
                    context
                      ..pop()
                      ..pushNamed(KRoute.notificationsSettingsDetails.name);
                  },
                  child: Text(
                    l10n.details,
                    style: AppTextStyle.bodyMedium12.copyWith(
                      color: context.customTheme.textText3Inverse,
                      decorationColor: context.customTheme.textText3Inverse,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
            ],

            /// BUTTONS
            Row(
              spacing: 8.w,
              children: [
                Expanded(
                  child: AppButton(
                    text: l10n.goToSettings,
                    onPressed: () {
                      context.pop();
                      openAppSettings();
                    },
                    background: isDark
                        ? context.customTheme.accentWhite
                        : context.customTheme.primary500,
                    textColor: isDark
                        ? context.customTheme.blackPrimary
                        : context.customTheme.accentWhite,
                  ),
                ),
                Expanded(
                  child: AppButton(
                    text: l10n.cancel,
                    onPressed: () => context.pop(),
                    background: Colors.transparent,
                    borderWidth: 1.w,
                    borderColor: isDark
                        ? context.customTheme.accentWhite
                        : context.customTheme.primary500,
                    textColor: isDark
                        ? context.customTheme.accentWhite
                        : context.customTheme.primary500,
                  ),
                ),
              ],
            ),

            SizedBox(height: 16.h),
          ],
        );
      },
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.steps});
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: context.customTheme.accentBG2,
        borderRadius: BorderRadius.circular(12.sp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          steps.length,
          (i) => Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: AppTextStyle.bodyRegular12.copyWith(
                    color: context.customTheme.primary500,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Text(
                    steps[i],
                    style: AppTextStyle.bodyRegular12.copyWith(
                      color: context.customTheme.textText2Inverse,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
