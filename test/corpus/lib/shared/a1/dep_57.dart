import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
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

part 'empty_stub.dart';

class UserNotificationsCubit extends SafeCubit<UserNotificationsState> {
  UserNotificationsCubit({
    bool autoInit = false,
    AnalyticsService? analytics,
    UserNotificationsRepository? repository,
    NotificationsPathRepository? pathRepository,
    AuthRepository? authRepository,
    AppLifecycleService? lifecycleService,
  })  : _analytics = analytics ??
            (getIt.isRegistered<AnalyticsService>()
                ? getIt<AnalyticsService>()
                : null),
        _repository = repository ?? getIt<UserNotificationsRepository>(),
        _pathRepository =
            pathRepository ?? getIt<NotificationsPathRepository>(),
        _authRepository = authRepository ??
            (getIt.isRegistered<AuthRepository>()
                ? getIt<AuthRepository>()
                : null),
        _lifecycleService = lifecycleService ??
            (getIt.isRegistered<AppLifecycleService>()
                ? getIt<AppLifecycleService>()
                : null),
        super(const UserNotificationsState()) {
    _initSubscriptions();
    if (autoInit) loadMore();
  }

  final AnalyticsService? _analytics;
  final UserNotificationsRepository _repository;
  final NotificationsPathRepository _pathRepository;
  final AuthRepository? _authRepository;
  final AppLifecycleService? _lifecycleService;
  StreamSubscription<UserDetails?>? _userSessionSubscription;
  StreamSubscription<AppLifecycleStatus>? _lifecycleSubscription;

  void _initSubscriptions() {
    _userSessionSubscription = _authRepository?.userSession.listen((user) {
      if (user == null || user.userUuid.isEmpty) {
        emit(const UserNotificationsState());
      } else {
        fetchUnreadCount();
      }
    });

    _lifecycleSubscription = _lifecycleService?.status.listen((status) {
      if (status == AppLifecycleStatus.opened) {
        fetchUnreadCount();
      }
    });
  }

  Future<void> fetchUnreadCount() async {
    final result = await _repository.getUnreadCount();
    result.fold(
      (_) {},
      (count) => emit(state.copyWith(unreadCount: count)),
    );
  }

  Future<void> loadMore({bool refresh = false}) async {
    if (state.status.isInProgress) return;
    if (!state.hasMore && !refresh) return;

    emit(
      refresh
          ? const UserNotificationsState(
              status: FormzSubmissionStatus.inProgress)
          : state.copyWith(status: FormzSubmissionStatus.inProgress),
    );

    final page = state.page + 1;
    final result = await _repository.getNotifications(page: page);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: FormzSubmissionStatus.failure,
          errorMessage: NetworkException.getErrorMessage(
              (failure as NetworkFailure).exception),
        ),
      ),
      (response) => emit(
        state.copyWith(
          status: FormzSubmissionStatus.success,
          items: [...state.items, ...response.results],
          page: page,
          hasMore: response.hasNext,
          unreadCount: page == 1 ? 0 : state.unreadCount,
        ),
      ),
    );
  }

  Future<void> open(UserNotificationModel item) async {
    await _analytics?.notificationItemOpened(
        type: item.notificationType, uid: item.uid);
    if (!item.isRead) await setRead(item, isRead: true);
    _pathRepository.openNotification(item.data);
  }

  Future<void> setRead(UserNotificationModel item,
      {required bool isRead}) async {
    final result = await _repository.setRead(uid: item.uid, isRead: isRead);
    result.fold(
      (_) {},
      (updated) => emit(
        state.copyWith(
            items: state.items
                .map((i) => i.uid == updated.uid ? updated : i)
                .toList()),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _userSessionSubscription?.cancel();
    await _lifecycleSubscription?.cancel();
    return super.close();
  }
}
