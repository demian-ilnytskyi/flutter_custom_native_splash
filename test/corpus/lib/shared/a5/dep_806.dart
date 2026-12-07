import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SystemUpdateContent extends StatelessWidget {
  const SystemUpdateContent({required this.notification, super.key});

  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTheme = context.appThemeExt;

    final data = notification.data;
    if (data is! SystemUpdateModel) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 440),
      decoration: BoxDecoration(
        color: appTheme.mainLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appTheme.mainMid),
      ),
      padding: const EdgeInsets.all(16),
      child: Text(
        data.updateList ?? '',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: appTheme.mainText,
          height: 1.5,
        ),
      ),
    );
  }
}
