import 'dart:async';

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

export 'empty_stub.dart';

class ItineraryCubit extends SafeCubit<ItineraryState> {
  ItineraryCubit({
    AuthRepository? authRepository,
    bool autoInit = true,
    item12RemoteConfigProvider? remoteConfigProvider,
  })  : _remoteConfigProvider = remoteConfigProvider ??
            (getIt.isRegistered<item12RemoteConfigProvider>()
                ? getIt<item12RemoteConfigProvider>()
                : null),
        super(const ItineraryState()) {
    if (autoInit) {
      final resolvedAuthRepository = authRepository ?? getIt<AuthRepository>();
      _lastUserUuid = resolvedAuthRepository.currentUser?.userUuid ?? '';
      _init(hasUser: _lastUserUuid.isNotEmpty);
      _userSessionSubscription =
          resolvedAuthRepository.userSession.listen(_onUserSessionChanged);
    }
  }

  final item12RemoteConfigProvider? _remoteConfigProvider;
  final ItineraryRepository _itineraryRepository = getIt<ItineraryRepository>();
  final LocalDataSource _localDataSource = getIt<LocalDataSource>();
  StreamSubscription<UserDetails?>? _userSessionSubscription;
  String _lastUserUuid = '';

  /// Returns whether the countdown dialog feature flag is enabled in item12 Remote Config.
  /// Awaits remote config activation if in progress, defaults to true if unreachable.
  Future<bool> getCountdownDialogEnabled() async {
    final provider = _remoteConfigProvider;
    if (provider != null) {
      await provider.waitActivated();
    }
    return isCountdownDialogEnabled;
  }

  /// Synchronous check using current provider state.
  bool get isCountdownDialogEnabled =>
      _remoteConfigProvider?.getBool(
        RemoteConfigConstants.showItineraryCountdownDialog,
        defaultValue: true,
      ) ??
      true;

  Future<void> _init({required bool hasUser}) async {
    await loadFromCache();
    if (hasUser) {
      await refresh();
    }
  }

  void _onUserSessionChanged(UserDetails? userDetails) {
    final newUuid = userDetails?.userUuid ?? '';
    if (newUuid == _lastUserUuid) return;
    _lastUserUuid = newUuid;
    if (newUuid.isNotEmpty) {
      // Any change to a non-empty uuid (fresh login, or switching accounts
      // without an intervening logout) must re-fetch for the new user.
      refresh();
    } else {
      clear();
    }
  }

  /// Synchronous-feeling cache read, called once at app boot so `TabsPage`
  /// can decide tab visibility before the network round-trip finishes.
  Future<void> loadFromCache() async {
    final cached = await _localDataSource.getItinerary();
    _emitFromModel(cached);
  }

  /// Hits the backend and reconciles cache. Called once by InitCubit after an
  /// already-logged-in relaunch, or once right after login/signup success.
  Future<void> refresh() async {
    emit(state.copyWith(isLoading: true));
    final result = await _itineraryRepository.getActiveItinerary();

    await result.fold(
      (failure) async {
        // Network/parse failure: keep whatever state we already have (cache-derived or previous),
        // just stop the loading spinner. Do not wipe cache on transient errors.
        emit(state.copyWith(isLoading: false));
      },
      (itineraryOrNull) async {
        if (itineraryOrNull == null) {
          // 404 == no active itinerary: clear cache, hide the tab.
          await _localDataSource.clearItinerary();
          AreaConfig.itineraryOverride = null;
          emit(const ItineraryState());
        } else {
          await _localDataSource.saveItinerary(itineraryOrNull);
          _emitFromModel(itineraryOrNull, isLoading: false);
          if (getIt.isRegistered<AnalyticsService>()) {
            unawaited(
              getIt<AnalyticsService>().itineraryLoaded(
                resort: itineraryOrNull.hotel?.region,
                daysUntilTrip: state.daysUntilTrip,
              ),
            );
          }
        }
      },
    );
  }

  /// Clears the cached itinerary and resets state. Called on logout/account
  /// deletion so the next user's session doesn't see a stale itinerary.
  Future<void> clear() async {
    await _localDataSource.clearItinerary();
    AreaConfig.itineraryOverride = null;
    emit(const ItineraryState());
  }

  void _emitFromModel(ItineraryModel? model, {bool isLoading = false}) {
    if (model == null) {
      AreaConfig.itineraryOverride = null;
      emit(ItineraryState(isLoading: isLoading));
      return;
    }
    AreaConfig.itineraryOverride =
        AreaConfig.matchRegionToResort(model.hotel?.region);
    final parsedStartDate = _resolveStartDate(model);
    emit(
      ItineraryState(
        hasActiveItinerary: true,
        startDate: parsedStartDate,
        flights: model.toFlightModels(),
        transfers: model.toTransferModels(),
        hotel: model.toHotelModel(),
        isLoading: isLoading,
      ),
    );
  }

  /// Falls back to the earliest known date (flight, transfer, or hotel check-in)
  /// when the backend doesn't populate `start_date` on the itinerary.
  DateTime? _resolveStartDate(ItineraryModel model) {
    if (model.startDate != null) {
      final parsed = DateTime.tryParse(model.startDate!);
      if (parsed != null) return parsed;
    }
    final candidates = [
      ...model.flights.map((f) => f.departAt),
      ...model.transfers.map((t) => t.departAt),
      model.hotel?.checkInAt,
    ].whereType<DateTime>().toList()
      ..sort();
    return candidates.firstOrNull;
  }

  @override
  Future<void> close() async {
    await _userSessionSubscription?.cancel();
    return super.close();
  }
}
