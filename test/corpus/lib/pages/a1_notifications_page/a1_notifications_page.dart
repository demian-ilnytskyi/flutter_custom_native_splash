import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a1/dep_51.dart';
import '../../shared/a1/dep_57.dart';
import '../../shared/a1/dep_3.dart';
import '../../shared/a1/dep_59.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_188.dart';
import '../../shared/a1/dep_197.dart';
import '../../shared/a1/dep_199.dart';
import '../../shared/a1/dep_204.dart';
import '../../shared/a1/dep_110.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    super.key,
    this.targetNotificationUid,
    this.targetTitle,
  });

  final String? targetNotificationUid;
  final String? targetTitle;

  static MaterialPageRoute<void> route({
    String? targetNotificationUid,
    String? targetTitle,
  }) =>
      MaterialPageRoute<void>(
        builder: (_) => NotificationsPage(
          targetNotificationUid: targetNotificationUid,
          targetTitle: targetTitle,
        ),
        settings: const RouteSettings(name: 'Hotel oscar v'),
      );

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> with RouteAware {
  @override
  void initState() {
    super.initState();
    if (getIt.isRegistered<NotificationRepository>()) {
      unawaited(
          getIt<NotificationRepository>().setNotificationsPageActive(true));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null) {
      appRouteObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPopNext() {
    if (getIt.isRegistered<NotificationRepository>()) {
      unawaited(
          getIt<NotificationRepository>().setNotificationsPageActive(true));
    }
  }

  @override
  void didPushNext() {
    if (getIt.isRegistered<NotificationRepository>()) {
      unawaited(
          getIt<NotificationRepository>().setNotificationsPageActive(false));
    }
  }

  @override
  void didPop() {
    if (getIt.isRegistered<NotificationRepository>()) {
      unawaited(
          getIt<NotificationRepository>().setNotificationsPageActive(false));
    }
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    if (getIt.isRegistered<NotificationRepository>()) {
      unawaited(
          getIt<NotificationRepository>().setNotificationsPageActive(false));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) {
              if (getIt.isRegistered<AnalyticsService>()) {
                getIt<AnalyticsService>().notificationsViewed();
              }
              return UserNotificationsCubit(autoInit: true);
            },
          ),
          BlocProvider.value(
            value: getIt<NotificationAdminAppsCubit>()..fetchAdminApps(),
          ),
        ],
        child: BackgroundWidget(
          imageName: 'India papa wh',
          child: SafeArea(
            bottom: false,
            child: BlocBuilder<NotificationAdminAppsCubit,
                NotificationAdminAppsState>(
              builder: (context, adminState) => ScaffoldWithBackButton(
                title: 'Quartz alpha hotel'.tr(),
                addBottomNavBar: false,
                rightWidget: adminState.hasAdminAccess
                    ? NotificationAdminButton(apps: adminState.apps)
                    : null,
                body: NotificationsBody(
                  targetNotificationUid: widget.targetNotificationUid,
                  targetTitle: widget.targetTitle,
                ),
              ),
            ),
          ),
        ),
      );
}
