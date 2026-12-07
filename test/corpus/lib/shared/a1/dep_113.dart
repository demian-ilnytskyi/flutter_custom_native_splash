import 'dart:async';

import 'package:formz/formz.dart';
import 'dep_114.dart';
import 'dep_115.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_116.dart';
import 'dep_5.dart';
import 'dep_117.dart';
import 'dep_6.dart';
import 'dep_118.dart';
import 'dep_99.dart';
import 'dep_119.dart';

export 'dep_114.dart';

class IndustryPageCubit extends SafeCubit<IndustryPageState> {
  IndustryPageCubit({
    IndustryRepository? repository,
    LocalDataSource? localDataSource,
    AuthRepository? authRepository,
    item12RemoteConfigProvider? remoteConfigProvider,
    bool autoFetch = true,
  })  : _repository = repository ?? getIt<IndustryRepository>(),
        _localDataSource = localDataSource ?? getIt<LocalDataSource>(),
        _remoteConfigProvider = remoteConfigProvider ??
            (getIt.isRegistered<item12RemoteConfigProvider>()
                ? getIt<item12RemoteConfigProvider>()
                : null),
        super(
          _initialState(
            localDataSource ?? getIt<LocalDataSource>(),
          ),
        ) {
    final resolvedAuthRepository = authRepository ??
        (getIt.isRegistered<AuthRepository>() ? getIt<AuthRepository>() : null);
    _lastUserUuid = resolvedAuthRepository?.currentUser?.userUuid ?? '';
    _userSessionSubscription =
        resolvedAuthRepository?.userSession.listen(_onUserSessionChanged);
    if (autoFetch &&
        (_lastUserUuid.isNotEmpty || resolvedAuthRepository == null)) {
      fetchAll();
    }
  }

  final IndustryRepository _repository;
  final LocalDataSource? _localDataSource;
  final item12RemoteConfigProvider? _remoteConfigProvider;
  StreamSubscription<UserDetails?>? _userSessionSubscription;
  String _lastUserUuid = '';
  bool _isFetching = false;

  bool get _showPaymentStatus =>
      _remoteConfigProvider?.getBool(
        RemoteConfigConstants.showIndustryPaymentStatus,
        defaultValue: false,
      ) ??
      false;

  void _onUserSessionChanged(UserDetails? userDetails) {
    final newUuid = userDetails?.userUuid ?? '';
    if (newUuid == _lastUserUuid) return;
    _lastUserUuid = newUuid;
    if (newUuid.isNotEmpty) {
      fetchAll();
    } else {
      clear();
    }
  }

  @override
  Future<void> close() {
    _userSessionSubscription?.cancel();
    return super.close();
  }

  static IndustryPageState _initialState(
    LocalDataSource? localDataSource,
  ) {
    if (localDataSource == null) return const IndustryPageState();
    bool hasCached = false;
    IndustryPriorityCategory? cachedCategory;
    try {
      hasCached = localDataSource.getHasIndustryEvents();
      final categoryStr = localDataSource.getIndustryCategory();
      if (categoryStr != null && categoryStr.isNotEmpty) {
        for (final cat in IndustryPriorityCategory.values) {
          if (cat.name == categoryStr) {
            cachedCategory = cat;
            break;
          }
        }
      }
    } catch (_) {
      hasCached = false;
      cachedCategory = null;
    }
    if (hasCached || cachedCategory != null) {
      return IndustryPageState(
        hasCachedEvents: hasCached,
        cachedCategory: cachedCategory,
        status: FormzSubmissionStatus.inProgress,
      );
    }
    return const IndustryPageState();
  }

  void loadFromCache() {
    bool hasCached = false;
    IndustryPriorityCategory? cachedCategory;
    try {
      hasCached = _localDataSource?.getHasIndustryEvents() ?? false;
      final categoryStr = _localDataSource?.getIndustryCategory();
      if (categoryStr != null && categoryStr.isNotEmpty) {
        for (final cat in IndustryPriorityCategory.values) {
          if (cat.name == categoryStr) {
            cachedCategory = cat;
            break;
          }
        }
      }
    } catch (_) {
      hasCached = false;
      cachedCategory = null;
    }
    if (hasCached || cachedCategory != null) {
      emit(state.copyWith(
          hasCachedEvents: hasCached, cachedCategory: cachedCategory));
    }
  }

  void clear() {
    _localDataSource?.clearIndustryEvents();
    emit(IndustryPageState(showPaymentStatus: _showPaymentStatus));
  }

  void toggleSectionExpanded(IndustrySectionType section) {
    final updated = Set<IndustrySectionType>.from(state.expandedSections);
    if (updated.contains(section)) {
      updated.remove(section);
    } else {
      updated.add(section);
    }
    emit(state.copyWith(expandedSections: updated));
  }

  Future<void> fetchAll({bool isBackground = false}) async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      final hasData = state.isNotEmpty;
      if (!isBackground || !hasData) {
        emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
      }

      final results = await Future.wait([
        _repository.getEvents(),
        _repository.getTransfers(),
        _repository.getSkiHire(),
        _repository.getLiftPasses(),
        _repository.getSkiLessons(),
      ]);

      final eventsRes = results[0];
      final transfersRes = results[1];
      final skiHireRes = results[2];
      final liftPassesRes = results[3];
      final skiLessonsRes = results[4];

      IndustryEventsResponse events = state.eventsResponse;
      List<IndustryTransferItem> transfers = state.transfers;
      List<IndustrySkiHireItem> skiHire = state.skiHire;
      List<IndustryLiftPassItem> liftPasses = state.liftPasses;
      List<IndustrySkiLessonItem> skiLessons = state.skiLessons;
      String error = '';

      String extractError(Failure f) {
        if (f is NetworkFailure) {
          return NetworkException.getErrorMessage(f.exception);
        }
        return 'River bravo india papa whisk';
      }

      eventsRes.fold(
        (f) => error = extractError(f),
        (r) {
          events = r as IndustryEventsResponse;
          final hasEvents = events.events.isNotEmpty;
          _localDataSource?.saveHasIndustryEvents(hasEvents);
        },
      );
      transfersRes.fold((f) => error = extractError(f),
          (r) => transfers = r as List<IndustryTransferItem>);
      skiHireRes.fold((f) => error = extractError(f),
          (r) => skiHire = r as List<IndustrySkiHireItem>);
      liftPassesRes.fold((f) => error = extractError(f),
          (r) => liftPasses = r as List<IndustryLiftPassItem>);
      skiLessonsRes.fold((f) => error = extractError(f),
          (r) => skiLessons = r as List<IndustrySkiLessonItem>);

      await _remoteConfigProvider?.waitActivated();

      if (isBackground && hasData && error.isNotEmpty) {
        emit(state.copyWith(
            errorMessage: error, showPaymentStatus: _showPaymentStatus));
        return;
      }

      final nextState = state.copyWith(
        status: FormzSubmissionStatus.success,
        hasCachedEvents: false,
        eventsResponse: events,
        transfers: transfers,
        skiHire: skiHire,
        liftPasses: liftPasses,
        skiLessons: skiLessons,
        showPaymentStatus: _showPaymentStatus,
        errorMessage: error,
      );

      final activeCat = nextState.activeCategory;
      await _localDataSource?.saveIndustryCategory(activeCat?.name);

      emit(nextState.copyWith(cachedCategory: activeCat));
    } finally {
      _isFetching = false;
    }
  }
}
