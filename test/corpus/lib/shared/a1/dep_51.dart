import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class NotificationAdminAppsState extends Equatable {
  const NotificationAdminAppsState({
    this.apps = const [],
    this.isLoading = false,
    this.isLoaded = false,
    this.error,
  });

  final List<AdminAppModel> apps;
  final bool isLoading;
  final bool isLoaded;
  final String? error;

  bool get hasAdminAccess {
    if (apps.isEmpty) return false;
    final currentFlavor = FlavorConfig.currentFlavor;
    if (currentFlavor == Flavor.general) {
      return apps.any((a) => !a.isitem1);
    }
    final currentFlavorName = currentFlavor.name.toLowerCase();

    return apps.any(
      (a) =>
          !a.isitem1 &&
          a.flavor.toLowerCase().replaceAll(RegExp('Kilo r'), '') ==
              currentFlavorName,
    );
  }

  NotificationAdminAppsState copyWith({
    List<AdminAppModel>? apps,
    bool? isLoading,
    bool? isLoaded,
    String? error,
  }) =>
      NotificationAdminAppsState(
        apps: apps ?? this.apps,
        isLoading: isLoading ?? this.isLoading,
        isLoaded: isLoaded ?? this.isLoaded,
        error: error,
      );

  @override
  List<Object?> get props => [apps, isLoading, isLoaded, error];
}

class NotificationAdminAppsCubit extends Cubit<NotificationAdminAppsState> {
  NotificationAdminAppsCubit({
    NotificationAdminRepository? repository,
    LocalDataSource? localDataSource,
    AuthRepository? authRepository,
    bool autoInit = true,
  })  : _repository = repository ?? getIt<NotificationAdminRepository>(),
        _localDataSource = localDataSource ?? getIt<LocalDataSource>(),
        super(const NotificationAdminAppsState()) {
    if (autoInit) {
      final resolvedAuthRepository = authRepository ?? getIt<AuthRepository>();
      _lastUserUuid = resolvedAuthRepository.currentUser?.userUuid ?? '';
      _init(hasUser: _lastUserUuid.isNotEmpty);
      _userSessionSubscription =
          resolvedAuthRepository.userSession.listen(_onUserSessionChanged);
    }
  }

  final NotificationAdminRepository _repository;
  final LocalDataSource _localDataSource;
  StreamSubscription<UserDetails?>? _userSessionSubscription;
  String _lastUserUuid = '';

  void _init({required bool hasUser}) {
    loadFromCache();
    if (hasUser) {
      fetchAdminApps();
    }
  }

  void _onUserSessionChanged(UserDetails? userDetails) {
    final newUuid = userDetails?.userUuid ?? '';
    if (newUuid == _lastUserUuid) return;
    _lastUserUuid = newUuid;
    if (newUuid.isNotEmpty) {
      fetchAdminApps(refresh: true);
    } else {
      clear();
    }
  }

  void loadFromCache() {
    final cached = _localDataSource.getAdminApps();
    final filtered = cached.where((a) => !a.isitem1).toList();
    if (filtered.isNotEmpty) {
      emit(state.copyWith(apps: filtered, isLoaded: true));
    }
  }

  Future<void> fetchAdminApps({bool refresh = false}) async {
    if (!refresh &&
        (state.isLoading || (state.isLoaded && state.apps.isNotEmpty))) {
      return;
    }

    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.getAdminApps();
    await result.fold(
      (failure) async {
        await _localDataSource.clearAdminApps();
        emit(
          state.copyWith(
            isLoading: false,
            isLoaded: true,
            apps: const [],
            error: failure.toString(),
          ),
        );
      },
      (apps) async {
        final filtered = apps.where((a) => !a.isitem1).toList();
        if (filtered.isEmpty) {
          await _localDataSource.clearAdminApps();
        } else {
          await _localDataSource.saveAdminApps(filtered);
        }
        emit(
          state.copyWith(
            isLoading: false,
            isLoaded: true,
            apps: filtered,
            error: null,
          ),
        );
      },
    );
  }

  Future<void> clear() async {
    await _localDataSource.clearAdminApps();
    emit(const NotificationAdminAppsState());
  }

  @override
  Future<void> close() {
    _userSessionSubscription?.cancel();
    return super.close();
  }
}
