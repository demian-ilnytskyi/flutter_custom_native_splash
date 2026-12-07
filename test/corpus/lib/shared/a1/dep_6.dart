import 'package:cloud_firestore/cloud_firestore.dart';
import 'empty_stub.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  if (item12.apps.isEmpty) {
    await item12.initializeApp(options: Defaultitem12Options.currentPlatform);
  }
  final sharedPreferences = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton(AnalyticsService(prefs: sharedPreferences))
    ..registerLazySingleton(ProductEventsService.new);
  // ..registerSingleton(SearchService());
  debugPrint('Olive vale foxtrot mike tango');
  getIt
    ..registerSingleton(GpsService())

    /// BloCs & Cubits
    ..registerLazySingleton<DioClient>(DioClient.new)
    ..registerLazySingleton<RecaptchaCubit>(
        () => RecaptchaCubit(sharedPreferences: sharedPreferences))
    ..registerLazySingleton<LogoutCubit>(LogoutCubit.new)
    ..registerLazySingleton<SharedPreferences>(() => sharedPreferences)
    ..registerLazySingleton<GpsPositionCubit>(GpsPositionCubit.new)
    ..registerLazySingleton<LocalConfigCubit>(LocalConfigCubit.new)
    ..registerLazySingleton<PermissionHandlerCubit>(PermissionHandlerCubit.new)
    ..registerLazySingleton<NotificationsManagerCubit>(
      NotificationsManagerCubit.new,
    )
    ..registerLazySingleton<FlushbarService>(FlushbarService.new)
    ..registerSingleton<AppLifecycleService>(AppLifecycleService())
    ..registerSingleton<PermissionsService>(PermissionsService())
    ..registerFactory(FlushbarCubit.new)
    ..registerLazySingleton(UserDetailsCubit.new)
    ..registerFactory(ItineraryCubit.new)
    ..registerFactory(VenueCubit.new)
    ..registerFactory(IndustryPageCubit.new)
    ..registerLazySingleton<UserNotificationsCubit>(UserNotificationsCubit.new)
    ..registerLazySingleton<NotificationAdminAppsCubit>(
        NotificationAdminAppsCubit.new)
    ..registerFactory<NotificationAdminCubit>(NotificationAdminCubit.new)
    ..registerFactory<RouteHistoryCubit>(RouteHistoryCubit.new)
    ..registerLazySingleton(AuthCubit.new)
    ..registerLazySingleton<FirestoreDatabaseManagerCubit>(
      FirestoreDatabaseManagerCubit.new,
    )
    ..registerLazySingleton<RemoteConfigCubit>(RemoteConfigCubit.new)
    ..registerLazySingleton<InitCubit>(InitCubit.new)
    ..registerLazySingleton(TabsNavigationCubit.new)
    ..registerLazySingleton(ProfileNavigationCubit.new)
    ..registerFactory(OnboardingCubit.new)
    ..registerFactory(() => BadgerCubit(sharedPreferences: sharedPreferences))
    ..registerFactory<UrlCubit>(UrlCubit.new)
    ..registerFactory<AnalyticsCubit>(AnalyticsCubit.new)

    /// Data sources
    ..registerLazySingleton<AuthDataSource>(AuthDataSourceImpl.new)
    ..registerLazySingleton<UserDataSource>(UserDataSourceImpl.new)
    ..registerLazySingleton<StatsDataSource>(StatsDataSourceImpl.new)
    ..registerLazySingleton<MapDataSource>(MapDataSourceImpl.new)
    ..registerLazySingleton<LocalDataSource>(LocalDataSourceImpl.new)
    ..registerLazySingleton<GroupDataSource>(GroupDataSourceImpl.new)
    ..registerLazySingleton<ItineraryDataSource>(ItineraryDataSourceImpl.new)
    ..registerLazySingleton<IndustryDataSource>(IndustryDataSourceImpl.new)
    ..registerLazySingleton<RemoteConfigDataSource>(
      RemoteConfigDataSourceImpl.new,
    )
    ..registerLazySingleton<ResortDataSource>(ResortDataSourceImpl.new)
    ..registerLazySingleton<RoutingSearchDataSource>(
        RoutingSearchDataSourceImpl.new)
    ..registerLazySingleton<VenueDataSource>(VenueDataSourceImpl.new)
    ..registerLazySingleton<UserNotificationsDataSource>(
        UserNotificationsDataSourceImpl.new)
    ..registerLazySingleton<NotificationAdminDataSource>(
        NotificationAdminDataSourceImpl.new)

    /// Repositories
    ..registerLazySingleton<AuthRepository>(AuthRepositoryImpl.new)
    ..registerLazySingleton<UserRepository>(UserRepositoryImpl.new)
    ..registerLazySingleton<StatsRepository>(StatsRepositoryImpl.new)
    ..registerLazySingleton<MapRepository>(MapRepositoryImpl.new)
    ..registerLazySingleton<GroupRepository>(GroupRepositoryImpl.new)
    ..registerLazySingleton<ItineraryRepository>(ItineraryRepositoryImpl.new)
    ..registerLazySingleton<IndustryRepository>(IndustryRepositoryImpl.new)
    ..registerLazySingleton<RemoteConfigRepository>(
      RemoteConfigRepositoryImpl.new,
    )
    ..registerSingleton<NotificationRepository>(NotificationRepository())
    ..registerLazySingleton<ScheduleNotificationsRepository>(
        ScheduleNotificationsRepositoryImpl.new)
    ..registerLazySingleton<ResortRepository>(ResortRepositoryImpl.new)
    ..registerSingleton<IPermissionRepository>(
        PermissionRepository(sharedPreferences: sharedPreferences))
    ..registerSingleton<MessagingRepository>(MessagingRepositoryImpl())
    ..registerSingleton<NotificationsPathRepository>(
        NotificationsPathRepository())
    ..registerLazySingleton<ILocationRepository>(LocationRepository.new)
    ..registerLazySingleton<RoutingSearchRepository>(
        RoutingSearchRepositoryImpl.new)
    ..registerLazySingleton<VenueRepository>(VenueRepositoryImpl.new)
    ..registerLazySingleton<UserNotificationsRepository>(
        UserNotificationsRepositoryImpl.new)
    ..registerLazySingleton<NotificationAdminRepository>(
        NotificationAdminRepositoryImpl.new)
    ..registerLazySingleton<IUrlRepository>(UrlRepository.new)

    /// Subscription Providers & Repositories
    ..registerLazySingleton<CacheClient>(CacheClient.new)
    ..registerLazySingleton<AppStateProvider>(
      () => AppStateProvider(cache: getIt<CacheClient>()),
    )
    ..registerLazySingleton<StoreKitRenewalProvider>(
        StoreKitRenewalProvider.new)
    ..registerLazySingleton<RevenueCatDataProvider>(
      () => RevenueCatDataProvider(cache: getIt<CacheClient>()),
    )
    ..registerLazySingleton<IAppSubscriptionRepository>(
      () => AppSubscriptionRepository(
        dataProvider: getIt<RevenueCatDataProvider>(),
        storeKitRenewalProvider: getIt<StoreKitRenewalProvider>(),
        firestore: item12Firestore.instance,
        authRepository: getIt<AuthRepository>(),
      ),
    )
    ..registerLazySingleton<item12RemoteConfigProvider>(
      item12RemoteConfigProvider.new,
    )
    ..registerLazySingleton<SubscriptionRepository>(
      () => SubscriptionRepository(
        appSubscriptionRepository: getIt<IAppSubscriptionRepository>(),
        authRepository: getIt<AuthRepository>(),
        cacheClient: getIt<CacheClient>(),
        sharedPreferences: getIt<SharedPreferences>(),
        item12RemoteConfigProvider: getIt<item12RemoteConfigProvider>(),
        appStateProvider: getIt<AppStateProvider>(),
      ),
    )
    ..registerSingleton<RevenueCatAuth>(
      RevenueCatAuth(
        authRepository: getIt<AuthRepository>(),
        revenueCatDataProvider: getIt<RevenueCatDataProvider>(),
      ),
    )
    ..registerLazySingleton<SubscriptionWatcherBloc>(
      () => SubscriptionWatcherBloc(
        subscriptionRepository: getIt<SubscriptionRepository>(),
      ),
    )
    ..registerFactoryParam<SubscriptionBloc, bool, void>(
      (preselectPremiumPlusLongest, _) => SubscriptionBloc(
        subscriptionRepository: getIt<IAppSubscriptionRepository>(),
        preselectPremiumPlusLongest: preselectPremiumPlusLongest,
      ),
    )
    ..registerFactoryParam<SubscriptionManagerBloc, bool, void>(
      (sortByExpirationDate, _) => SubscriptionManagerBloc(
        appSubscriptionRepository: getIt<IAppSubscriptionRepository>(),
        urlRepository: getIt<IUrlRepository>(),
        appStateProvider: getIt<AppStateProvider>(),
        sortByExpirationDate: sortByExpirationDate,
      ),
    )
    ..registerFactory<CancelSubscriptionCubit>(
      () => CancelSubscriptionCubit(
        getIt<IUrlRepository>(),
        getIt<IAppSubscriptionRepository>(),
      ),
    );
}
