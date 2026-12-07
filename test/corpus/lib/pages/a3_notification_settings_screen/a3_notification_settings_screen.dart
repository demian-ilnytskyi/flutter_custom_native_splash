import 'package:flutter/material.dart';
import '../../shared/a3/dep_487.dart';
import '../../shared/a3/dep_489.dart';
import '../../shared/a3/dep_434.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: context.customTheme.accentBG2,
      title: context.l10n.notificationSettings,
      appBar: CustomAppBar(
        title: context.l10n.notificationSettings,
        path: KRoute.profile,
      ),
      body: const NotificationSettingsBlocProvider(
        child: NotificationSettingsBody(),
      ),
    );
  }
}
