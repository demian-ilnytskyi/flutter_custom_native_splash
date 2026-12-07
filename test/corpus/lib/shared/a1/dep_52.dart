import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:get_it/get_it.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class NotificationsManagerCubit extends SafeCubit<NotificationsManagerState> {
  NotificationsManagerCubit() : super(const NotificationsManagerState()) {
    _pathSubscription = _pathRepository.pathData.listen(_handleNotification);
    _readyCompleter.future
        .timeout(const Duration(seconds: 10), onTimeout: () {})
        .then((_) {
      final currentPath = _pathRepository.getCurrentPath;
      if (currentPath != null) {
        _handleNotification(currentPath);
      }
    });
  }

  final _permissionHandlerCubit = GetIt.I.get<PermissionHandlerCubit>();
  final _pathRepository = GetIt.I.get<NotificationsPathRepository>();
  StreamSubscription<BaseNotificationModel>? _pathSubscription;
  final _readyCompleter = Completer<void>();

  Future<void> initState() async {
    await _permissionHandlerCubit.requestNotificationsPermission();
  }

  void notificationsReady() {
    if (!_readyCompleter.isCompleted) {
      _readyCompleter.complete();
    }
    // BlocListener only reacts to transitions after it subscribes, so a
    // notification that already arrived before TabsPage mounted would be
    // silently missed. Re-emit it on the next microtask, once the
    // BlocListener built in this same frame has finished subscribing.
    final pending = state.notification;
    if (pending != null) {
      scheduleMicrotask(() {
        if (isAlive) {
          emit(state.copyWith(clearNotification: true));
          emit(state.copyWith(notification: pending));
        }
      });
    }
  }

  void _handleNotification(BaseNotificationModel notification) {
    getIt<AnalyticsService>()
        .pushNotificationOpened(type: notification.type.name);
    emit(state.copyWith(notification: notification));
  }

  void consumeNotification() {
    emit(state.copyWith(clearNotification: true));
  }

  @override
  Future<void> close() {
    _pathSubscription?.cancel();
    return super.close();
  }
}
