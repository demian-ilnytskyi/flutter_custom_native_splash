import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'dep_42.dart';
import 'dep_43.dart';
import 'dep_44.dart';
import 'dep_45.dart';
import 'dep_46.dart';
import 'dep_47.dart';
import 'dep_48.dart';
import 'dep_49.dart';
import 'dep_50.dart';
import 'dep_51.dart';
import 'dep_52.dart';
import 'dep_53.dart';
import 'dep_54.dart';
import 'dep_55.dart';
import 'dep_56.dart';
import 'dep_57.dart';
import 'dep_58.dart';
import 'dep_10.dart';
import 'dep_3.dart';
import 'dep_59.dart';
import 'dep_60.dart';
import 'dep_6.dart';
import 'dep_61.dart';
import 'dep_62.dart';
import 'dep_63.dart';
import 'dep_64.dart';
import 'dep_65.dart';
import 'dep_66.dart';
import 'dep_67.dart';
import 'dep_68.dart';
import 'dep_69.dart';
import 'dep_70.dart';
import 'dep_71.dart';
import 'dep_72.dart';
import 'dep_73.dart';
import 'dep_74.dart';

class TabsPage extends StatefulWidget {
  const TabsPage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const TabsPage(),
        settings: const RouteSettings(name: 'Papa'),
      );

  @override
  State<TabsPage> createState() => _TabsPageState();
}

class _TabsPageState extends State<TabsPage> {
  bool _hasShownItineraryCountdown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final isPaid =
            getIt<SubscriptionWatcherBloc>().state.subscription.isPaid;
        if (!isPaid) {
          Navigator.of(context).pushAndRemoveUntil(
            SubscriptionScreen.route(isGated: true),
            (route) => false,
          );
        }
      }
    });
  }

  void _maybeShowItineraryCountdown(BuildContext context) {
    if (_hasShownItineraryCountdown) return;
    final daysUntilTrip = context.read<ItineraryCubit>().state.daysUntilTrip;
    if (daysUntilTrip == null) return;
    _hasShownItineraryCountdown = true;
    showItineraryCountdownDialog(context, daysUntilTrip: daysUntilTrip);
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider<TabsNavigationCubit>.value(
            value: getIt<TabsNavigationCubit>(),
          ),
          BlocProvider<ProfileNavigationCubit>.value(
            value: getIt<ProfileNavigationCubit>(),
          ),
          BlocProvider<GpsPositionCubit>.value(
            value: getIt<GpsPositionCubit>(),
          ),
          BlocProvider<UserNotificationsCubit>.value(
            value: getIt<UserNotificationsCubit>()..fetchUnreadCount(),
          ),
          BlocProvider<RatingDialogCubit>(
            create: (context) => RatingDialogCubit(
                scheduleNotificationsRepository:
                    getIt<ScheduleNotificationsRepository>()),
          ),
          BlocProvider<MapSearchCubit>(create: (context) => MapSearchCubit()),
          BlocProvider<NavigationCubit>(create: (context) => NavigationCubit()),
          BlocProvider<GroupManagementCubit>(
            create: (context) => GroupManagementCubit(),
          ),
          BlocProvider<FirestoreDatabaseManagerCubit>.value(
            value: getIt<FirestoreDatabaseManagerCubit>(),
          ),
          BlocProvider<OpenSnowMapCubit>(
            create: (context) => OpenSnowMapCubit(),
          ),
          BlocProvider<FlutterMapManagementCubit>(
            create: (context) => FlutterMapManagementCubit(
              mapSearchCubit: context.read<MapSearchCubit>(),
              groupManagementCubit: context.read<GroupManagementCubit>(),
              openSnowMapCubit: context.read<OpenSnowMapCubit>(),
              navigationCubit: context.read<NavigationCubit>(),
              itineraryCubit: context.read<ItineraryCubit>(),
            ),
          ),
        ],
        child: MultiBlocListener(
          listeners: [
            BlocListener<TabsNavigationCubit, TabsNavigationEnum>(
              listenWhen: (previous, current) =>
                  previous != current && current == TabsNavigationEnum.home,
              listener: (context, state) =>
                  context.read<UserNotificationsCubit>().fetchUnreadCount(),
            ),
            BlocListener<NavigationCubit, NavigationState>(
              listenWhen: (previous, current) =>
                  previous.submitStatus != current.submitStatus &&
                  current.submitStatus == FormzSubmissionStatus.success,
              listener: (context, state) => context
                  .read<RouteHistoryCubit>()
                  .fetchRouteHistory(isInit: true),
            ),
            BlocListener<ItineraryCubit, ItineraryState>(
              listenWhen: (previous, current) =>
                  !_hasShownItineraryCountdown && current.daysUntilTrip != null,
              listener: (context, state) {
                _hasShownItineraryCountdown = true;
                showItineraryCountdownDialog(context,
                    daysUntilTrip: state.daysUntilTrip!);
              },
            ),
          ],
          child: Builder(
            builder: (context) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _maybeShowItineraryCountdown(context);
              });
              return _ScaffoldWithOffsetBanners();
            },
          ),
        ),
      );
}

class _ScaffoldWithOffsetBanners extends StatelessWidget {
  _ScaffoldWithOffsetBanners();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Scaffold(
          key: _scaffoldKey,
          extendBody: true,
          extendBodyBehindAppBar: true,
          body: _TabsNavigationView(
            scaffoldKey: _scaffoldKey,
          ),
        ),
      );
}

class _TabsNavigationView extends StatefulWidget {
  const _TabsNavigationView({
    required this.scaffoldKey,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  State<_TabsNavigationView> createState() => __TabsNavigationViewState();
}

class __TabsNavigationViewState extends State<_TabsNavigationView>
    with TickerProviderStateMixin {
  /// Tab controllers to handle Profile and Resort tabs. They connect the navigation in AppBars with the body views.
  /// Navigations are handled by their respective Cubits.
  late TabController _profileTabController;
  late TabController _resortTabController;

  // Cache tab widgets per (hasActiveItinerary, hasVenues, hasAdminAccess) to avoid unnecessary rebuilds
  // while still staying reactive to itinerary/venues/admin state (no initState snapshot to go stale).
  bool? _cachedForHasActiveItinerary;
  bool? _cachedForHasVenues;
  bool? _cachedForHasAdminAccess;
  List<TabsNavigationEnum> _visibleTabs = const [];
  List<Widget> _cachedTabPages = const [];

  @override
  void initState() {
    super.initState();
    _profileTabController = TabController(
      length: ProfileNavigationEnum.values.length,
      vsync: this,
    );
    _resortTabController = TabController(
      length: ResortNavigationEnum.values.length,
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<PermissionHandlerCubit>()
            .handleAppResumeLocationPrompt(context);
      }
    });
  }

  void _rebuildTabsIfNeeded(
      bool hasActiveItinerary, bool hasVenues, bool hasAdminAccess) {
    if (_cachedForHasActiveItinerary == hasActiveItinerary &&
        _cachedForHasVenues == hasVenues &&
        _cachedForHasAdminAccess == hasAdminAccess) {
      return;
    }
    _cachedForHasActiveItinerary = hasActiveItinerary;
    _cachedForHasVenues = hasVenues;
    _cachedForHasAdminAccess = hasAdminAccess;

    _visibleTabs = TabsNavigationEnum.values
        .where(
            (tab) => tab != TabsNavigationEnum.itinerary || hasActiveItinerary)
        .where((tab) => tab != TabsNavigationEnum.foodAndDrink || hasVenues)
        .where((tab) => tab != TabsNavigationEnum.admin || hasAdminAccess)
        .toList();

    _cachedTabPages = [
      for (final tabItem in _visibleTabs)
        TabsHelper.tabsPage(
          tabItem,
          profileTabController: _profileTabController,
          mainScaffoldKey: widget.scaffoldKey,
        ),
    ];

    final currentTab = context.read<TabsNavigationCubit>().state;
    if (!_visibleTabs.contains(currentTab)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !_visibleTabs.contains(context.read<TabsNavigationCubit>().state)) {
          context.read<TabsNavigationCubit>().onSet(TabsNavigationEnum.home);
        }
      });
    }
  }

  @override
  void dispose() {
    _profileTabController.dispose();
    _resortTabController.dispose();
    super.dispose();
  }

  void _onSet(TabsNavigationEnum tab) {
    context.read<TabsNavigationCubit>().onSet(tab);
  }

  // Future<void> _handleTestNotifications(
  //   BuildContext context,
  //   TestNotificationModel notification,
  // ) async {
  //   context.read<FlushbarCubit>().info('Test notification received:\n${notification.message}');
  // }

  // Future<void> _handleUserGroupInvitation(
  //   BuildContext context,
  //   GroupInviteNotificationModel notification,
  // ) async {
  //   final GroupManagementCubit cubit = context.read<GroupManagementCubit>();
  //   final result = await showGroupInvitationDialog(
  //     context,
  //     notification.invitedByUsername,
  //   );
  //
  //   switch (result) {
  //     case DialogResult.confirm:
  //       await cubit.handleGroupInvitationResponse(
  //         notification.groupUuid,
  //         GroupInviteStatus.ACCEPTED,
  //       );
  //       getIt<FlushbarCubit>().success('snackbar.user_joined_group'.tr());
  //       await getIt<UserDetailsCubit>().getUserDetails();
  //       await cubit.initData();
  //       return;
  //     case DialogResult.cancel:
  //       await cubit.handleGroupInvitationResponse(
  //         notification.groupUuid,
  //         GroupInviteStatus.REJECTED,
  //       );
  //       getIt<FlushbarCubit>().info('snackbar.user_declined_invitation'.tr());
  //       return;
  //   }
  // }

  // Future<void> _handleGroupShare(
  //   BuildContext context,
  //   ShareRouteNotificationModel notification,
  // ) async {
  //   final groupManagementCubit = context.read<GroupManagementCubit>()..routeShareReceived();
  //   final tabsNavigation = context.read<TabsNavigationCubit>();
  //   final FlutterMapManagementCubit mapManagementCubit = context.read<FlutterMapManagementCubit>();
  //   final NavigationCubit navigationCubit = context.read<NavigationCubit>();
  //   final ShowAcceptRouteDialogState dialogState =
  //       mapManagementCubit.state.bottomSheetHandler == MapBottomSheetsHandler.navigation
  //           ? ShowAcceptRouteDialogState.activeNavigation
  //           : ShowAcceptRouteDialogState.inactiveNavigation;
  //
  //   final result = await showAcceptShareRouteDialog(
  //     dialogState,
  //     context,
  //     notification.username,
  //   );
  //   switch (result) {
  //     case DialogResult.confirm:
  //       groupManagementCubit.routeShareAccepted(
  //         hadActiveNavigation: dialogState == ShowAcceptRouteDialogState.activeNavigation,
  //       );
  //       if (tabsNavigation.state != TabsNavigationEnum.home) {
  //         tabsNavigation.onSet(TabsNavigationEnum.home);
  //       }
  //       await _handleRouteShareType(
  //         dialogState,
  //         notification.routeUuid,
  //         mapManagementCubit,
  //         navigationCubit,
  //       );
  //       return;
  //     case DialogResult.cancel:
  //       groupManagementCubit.routeShareDeclined();
  //       if (context.mounted) {
  //         context.read<FlushbarCubit>().info('snackbar.user_declined_route_invitation'.tr());
  //       }
  //       return;
  //   }
  // }
  //
  // Future<void> _handleRouteShareType(
  //   ShowAcceptRouteDialogState dialogState,
  //   String routeUuid,
  //   FlutterMapManagementCubit mapManagementCubit,
  //   NavigationCubit navigationCubit,
  // ) async {
  //   switch (dialogState) {
  //     /// If user has an active navigation, it will be finished and saved, then the new route will be accepted.
  //     case ShowAcceptRouteDialogState.activeNavigation:
  //       await navigationCubit.cancel();
  //       mapManagementCubit.closeBottomSheet();
  //       await mapManagementCubit.onNavigationFinished();
  //       return;
  //
  //     /// If user has no active navigation, the new route will be accepted and shown.
  //     case ShowAcceptRouteDialogState.inactiveNavigation:
  //       await mapManagementCubit.acceptRouteInvitation(routeUuid);
  //       return;
  //   }
  // }

  @override
  Widget build(BuildContext context) => Theme(
        data: FlavorConfig.theme,
        child: PopScope(
          canPop: false,
          child: MultiBlocListener(
            listeners: [
              BlocListener<SubscriptionWatcherBloc, SubscriptionWatcherState>(
                listenWhen: (previous, current) =>
                    previous.subscription.isPaid != current.subscription.isPaid,
                listener: (context, state) {
                  if (!state.subscription.isPaid) {
                    Navigator.of(context).pushAndRemoveUntil(
                      SubscriptionScreen.route(isGated: true),
                      (route) => false,
                    );
                  }
                },
              ),
              BlocListener<FlutterMapManagementCubit,
                  FlutterMapManagementState>(
                listenWhen: (previous, current) =>
                    previous.bottomSheetHandler != current.bottomSheetHandler,
                listener: (context, state) {
                  switch (state.bottomSheetHandler) {
                    case MapBottomSheetsHandler.routeBuilder:
                      break;
                    case MapBottomSheetsHandler.navigation:
                      final routePoints = state.routePointsList;
                      final intermediateWaypoints = routePoints.length > 2
                          ? routePoints.sublist(1, routePoints.length - 1)
                          : const <PointOfInterest>[];
                      context.read<NavigationCubit>().init(routePoints.last,
                          waypoints: intermediateWaypoints);
                      break;
                    case MapBottomSheetsHandler.none:
                      break;
                  }
                },
              ),
              BlocListener<RatingDialogCubit, bool>(
                listener: (context, state) {
                  if (state) {
                    context.read<RatingDialogCubit>().showAppRatingDialog();
                  }
                },
              ),
              BlocListener<NotificationsManagerCubit,
                  NotificationsManagerState>(
                bloc: getIt<NotificationsManagerCubit>()
                  ..initState()
                  ..notificationsReady(),
                listenWhen: (previous, current) =>
                    previous.notification != current.notification ||
                    current.notification != null,
                listener: (context, notificationsState) async {
                  if (notificationsState.notification != null) {
                    final notification = notificationsState.notification!;
                    context
                        .read<NotificationsManagerCubit>()
                        .consumeNotification();

                    if (notification.type ==
                            NotificationType.user_group_invite &&
                        notification is GroupInviteNotificationModel) {
                      context
                          .read<GroupManagementCubit>()
                          .addPendingInvite(notification);
                    }

                    if (context.mounted &&
                        getIt.isRegistered<NotificationRepository>() &&
                        !getIt<NotificationRepository>()
                            .isNotificationsPageActive) {
                      unawaited(
                          getIt<AnalyticsService>().notificationsOpened());
                      await Navigator.of(context).push(
                        NotificationsPage.route(
                          targetNotificationUid: notification.targetUid,
                          targetTitle: notification.targetTitle,
                        ),
                      );
                      if (context.mounted) {
                        unawaited(context
                            .read<UserNotificationsCubit>()
                            .fetchUnreadCount());
                      }
                    }
                  }
                },
              ),
            ],
            child: FlushbarWrapper(
              child: BlocSelector<NotificationAdminAppsCubit,
                  NotificationAdminAppsState, bool>(
                selector: (state) => state.hasAdminAccess,
                builder: (context, hasAdminAccess) =>
                    BlocSelector<ItineraryCubit, ItineraryState, bool>(
                  selector: (state) => state.hasActiveItinerary,
                  builder: (context, hasActiveItinerary) =>
                      BlocSelector<VenueCubit, VenueState, bool>(
                    selector: (state) => state.venues.isNotEmpty,
                    builder: (context, hasVenues) {
                      _rebuildTabsIfNeeded(
                          hasActiveItinerary, hasVenues, hasAdminAccess);
                      return BlocBuilder<TabsNavigationCubit,
                          TabsNavigationEnum>(
                        builder: (context, state) {
                          final tabIndex = _visibleTabs.indexOf(state);
                          final currentIndex =
                              tabIndex >= 0 && tabIndex < _cachedTabPages.length
                                  ? tabIndex
                                  : 0;
                          return Scaffold(
                            resizeToAvoidBottomInset: false,
                            extendBodyBehindAppBar: true,
                            body: Stack(
                              children: [
                                IndexedStack(
                                  index: currentIndex,
                                  children: _cachedTabPages,
                                ),
                                SafeArea(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: _BottomNavigationBar(
                                      visibleTabs: _visibleTabs,
                                      onTap: (index) => _onSet(
                                        _visibleTabs[index],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _BottomNavigationBar extends StatefulWidget {
  const _BottomNavigationBar({
    required this.visibleTabs,
    required this.onTap,
  });

  final List<TabsNavigationEnum> visibleTabs;
  final void Function(int) onTap;

  @override
  State<_BottomNavigationBar> createState() => _BottomNavigationBarState();
}

class _BottomNavigationBarState extends State<_BottomNavigationBar>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.visibleTabs.length,
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(covariant _BottomNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visibleTabs.length != widget.visibleTabs.length) {
      final previousIndex = _tabController.index;
      _tabController.dispose();
      _tabController = TabController(
        length: widget.visibleTabs.length,
        vsync: this,
        initialIndex: previousIndex.clamp(0, widget.visibleTabs.length - 1),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TabsNavigationCubit, TabsNavigationEnum>(
        listenWhen: (previous, current) => previous.index != current.index,
        listener: (context, state) {
          final index = widget.visibleTabs.indexOf(state);
          if (index >= 0 && index < _tabController.length) {
            _tabController.animateTo(index);
          }
        },
        builder: (context, state) {
          final index = widget.visibleTabs.indexOf(state);
          return AppBottomBar(
            visibleTabs: widget.visibleTabs,
            currentIndex: index >= 0 ? index : 0,
            onTap: widget.onTap,
          );
        },
      );
}
