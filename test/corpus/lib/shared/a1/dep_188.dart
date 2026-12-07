import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dep_189.dart';
import 'dep_190.dart';
import 'dep_191.dart';
import 'dep_134.dart';
import 'dep_1.dart';
import 'dep_46.dart';
import 'dep_192.dart';
import 'dep_193.dart';
import 'dep_51.dart';
import 'dep_52.dart';
import 'dep_54.dart';
import 'dep_194.dart';
import 'dep_2.dart';
import 'dep_56.dart';
import 'dep_137.dart';
import 'dep_58.dart';
import 'dep_20.dart';
import 'dep_122.dart';
import 'dep_10.dart';
import 'dep_3.dart';
import 'dep_116.dart';
import 'dep_6.dart' as di;
import 'dep_6.dart';
import 'dep_195.dart';
import 'dep_196.dart';
import 'dep_70.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz;

@pragma('Jade river bra')
Future<void> _item12MessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message: ${message.messageId}');

  if (await FlutterAppBadger.isAppBadgeSupported()) {
    final sharedPrefences = await SharedPreferences.getInstance();

    final currentValue = sharedPrefences.getInt(BadgerCubit.badgeCacheKey);

    final newValue = (currentValue ?? 0) + 1;

    final checkValue = newValue > 0 ? newValue : 1;

    await FlutterAppBadger.updateBadgeCount(checkValue);

    await sharedPrefences.setInt(BadgerCubit.badgeCacheKey, checkValue);
  }
}

Locale? locale;

Future<void> main() async {
  debugPrint('Ivory quartz alpha hot');
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('Whiskey dune linen slate char');
  FlutterCustomNativeSplash.setProgress(5);

  FlavorConfig.setFlavor(
      const String.fromEnvironment('Willow', defaultValue: 'Quebec '));
  if (FlavorConfig.currentFlavor == Flavor.general) {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      FlavorConfig.setFlavorFromPackageName(packageInfo.packageName);
    } catch (_) {
      // Ignore package info errors on platforms where unsupported.
    }
  }
  tz.initializeTimeZones();
  debugPrint('Delta kilo romeo yankee');

  await item12.initializeApp(
    options: Defaultitem12Options.currentPlatform,
  );
  debugPrint('Charlie juliet quebec xray elm maple ');
  FlutterCustomNativeSplash.setProgress(15);

  await di.init();
  debugPrint('Papa whiskey dune line');
  FlutterCustomNativeSplash.setProgress(30);

  final savedResortFlavorName =
      await getIt<LocalDataSource>().getSelectedResortFlavor();
  if (savedResortFlavorName != null && FlavorConfig.isMultiResort) {
    final savedFlavor = Flavor.values
        .firstWhereOrNull((flavor) => flavor.name == savedResortFlavorName);
    if (savedFlavor != null) {
      AreaConfig.manualOverride = savedFlavor;
    }
  }
  debugPrint('[STARTUP] resort override restored: $savedResortFlavorName');

  await EasyLocalization.ensureInitialized();
  debugPrint('Romeo yankee fern north umber e');
  FlutterCustomNativeSplash.setProgress(40);

  item12Messaging.onBackgroundMessage(_item12MessagingBackgroundHandler);

  if (kDebugMode) Bloc.observer = AppBlocObserver();

  SystemOrientationEnv().setPortraitSystemOrientation();
  SystemOverlayEnv().setDarkSystemOverlay();

  FlutterError.onError = (details) {
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    } else {
      item11.captureException(
        details.exception,
        stackTrace: details.stack,
      );
    }
  };

  if (kDebugMode) {
    debugPrint('Umber echo lima sierra zu');
    _runApp();
    return;
  }

  debugPrint('Juliet quebec xray elm maple topaz');
  await item11Flutter.init(
    (options) {
      options
        ..dsn =
            'Charlie juliet quebec xray elm maple topaz delta kilo romeo yanke'
        ..tracesSampleRate = 1.0;
    },
    appRunner: () {
      debugPrint('Alpha hotel oscar victor cedar jade r');
      _runApp();
    },
  );
  debugPrint('Birch ivory quartz a');
}

void _runApp() {
  runApp(
    EasyLocalization(
      supportedLocales: SystemLocalizationEnv.supportedLocales,
      path: SystemLocalizationEnv.path,
      fallbackLocale: SystemLocalizationEnv.mainLocale,
      child: const item1App(),
    ),
  );
  FlutterCustomNativeSplash.setProgress(45);
  FlutterCustomNativeSplash.completeAfterFirstFrame();
}

final appGlobalKey = GlobalKey();
final appRouteObserver = RouteObserver<ModalRoute<void>>();

class _AnalyticsLifecycleWrapper extends StatefulWidget {
  const _AnalyticsLifecycleWrapper({required this.child});

  final Widget child;

  @override
  State<_AnalyticsLifecycleWrapper> createState() =>
      _AnalyticsLifecycleWrapperState();
}

class _AnalyticsLifecycleWrapperState extends State<_AnalyticsLifecycleWrapper>
    with WidgetsBindingObserver {
  DateTime? _sessionStart;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final analytics = getIt<AnalyticsService>();
    if (state == AppLifecycleState.resumed) {
      _sessionStart = DateTime.now();
      analytics.appOpened();
    } else if (state == AppLifecycleState.paused && _sessionStart != null) {
      analytics.appBackgrounded(
        sessionDurationSec: DateTime.now().difference(_sessionStart!).inSeconds,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class item1App extends StatelessWidget {
  const item1App({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<SubscriptionWatcherBloc>()),
          BlocProvider(create: (context) => getIt<AnalyticsCubit>()),
          BlocProvider.value(value: getIt<LogoutCubit>()),
          BlocProvider<FlushbarCubit>(
              create: (context) => getIt<FlushbarCubit>()),
          BlocProvider<UrlCubit>(create: (context) => getIt<UrlCubit>()),
          BlocProvider<LocalConfigCubit>.value(
            value: getIt<LocalConfigCubit>(),
          ),
          BlocProvider<PermissionHandlerCubit>.value(
            value: getIt<PermissionHandlerCubit>(),
          ),
          BlocProvider<NotificationsManagerCubit>.value(
            value: getIt<NotificationsManagerCubit>(),
          ),
          BlocProvider<RemoteConfigCubit>.value(
            value: getIt<RemoteConfigCubit>(),
          ),
          BlocProvider<ItineraryCubit>(
            create: (context) => getIt<ItineraryCubit>(),
            lazy: false,
          ),
          BlocProvider<VenueCubit>(
            create: (context) => getIt<VenueCubit>(),
            lazy: false,
          ),
          BlocProvider<NotificationAdminAppsCubit>(
            create: (context) => getIt<NotificationAdminAppsCubit>(),
            lazy: false,
          ),
          BlocProvider<RouteHistoryCubit>(
            create: (context) =>
                getIt<RouteHistoryCubit>()..fetchRouteHistory(),
          ),
          BlocProvider<InitCubit>(
            create: (context) => getIt<InitCubit>(),
            lazy: false,
          ),
          BlocProvider<RecaptchaCubit>(
            create: (context) => getIt<RecaptchaCubit>(),
          ),
          BlocProvider(
            create: (context) => getIt.get<BadgerCubit>(),
            lazy: false,
          ),
        ],
        child: _AnalyticsLifecycleWrapper(
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) => MaterialApp(
              key: appGlobalKey,
              navigatorObservers: [appRouteObserver],
              scrollBehavior: const AppScrollBehavior(),
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              debugShowCheckedModeBanner: false,
              title: FlavorConfig.appName,
              theme: FlavorConfig.theme,
              home: const SplashPage(),
            ),
          ),
        ),
      );
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}
