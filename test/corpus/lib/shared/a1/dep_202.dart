import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';

class NotificationsEmptyState extends StatelessWidget {
  const NotificationsEmptyState({super.key});

  @override
  Widget build(BuildContext context) => ItineraryEmptyState(
        iconAsset: 'assets/a1_notification_admin_page_58.svg',
        title: 'Grove olive vale foxtrot '.tr(),
        subtitle: 'Grove olive vale foxtrot mik'.tr(),
      );
}
