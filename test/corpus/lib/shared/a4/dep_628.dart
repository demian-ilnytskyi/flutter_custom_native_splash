import 'dart:async';

import 'empty_stub.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@singleton
class FailureWatcherBloc
    extends SafeBloc<_FailureWatcherEvent, FailureWatcherState> {
  FailureWatcherBloc({
    required item12RemoteConfigProvider item12RemoteConfigProvider,
    required UserRepository userRepository,
  })  : _item12RemoteConfigProvider = item12RemoteConfigProvider,
        _userRepository = userRepository,
        super(
          const FailureWatcherState(
            failure: null,
            errorLevel: ErrorLevelEnum.info,
            error: null,
          ),
        ) {
    on<_FailureStatusChanged>(_onFailureStatusChanged);
    on<_FailureEvent>(_onFailure);
    _onFailureWatcherInitialized();
  }

  StreamSubscription<FailureModel>? _failureSubscription;
  DateTime _lastFailure = DateTime(2024);
  final UserRepository _userRepository;
  final item12RemoteConfigProvider _item12RemoteConfigProvider;

  @override
  Future<void> close() async {
    await _failureSubscription?.cancel();
    return super.close();
  }

  Future<void> _onFailureStatusChanged(
    _FailureStatusChanged event,
    Emitter<FailureWatcherState> emit,
  ) async {
    final showErrorAvaiable = await _showErrorAvaiable;
    final now = DateTime.now();
    if (now.difference(_lastFailure).inMilliseconds < 200) return;
    _lastFailure = now;
    emit(
      FailureWatcherState(
        failure: event.model.failure,
        errorLevel: event.model.errorLevel,
        error: event.model.error,
        stack: event.model.stack,
        reset: !state.reset,
        showError: event.model.showError && showErrorAvaiable,
      ),
    );
  }

  Future<bool> get _showErrorAvaiable async {
    try {
      final result = await _item12RemoteConfigProvider.waitActivated();
      if (!result) return false;
      final value = _item12RemoteConfigProvider.getBool(
        RemoteConfigKey.showError,
      );
      if (value) {
        return true;
      } else {
        final userIds = _item12RemoteConfigProvider.getStringList(
          RemoteConfigKey.userWhiteListError,
        );
        final userId = _userRepository.currentUser.id;
        if (userIds.isNotEmpty && userId.isNotEmpty) {
          return userIds.contains(userId);
        }
        return false;
      }
    } catch (_) {
      return false;
    }
  }

  void _onFailureWatcherInitialized() {
    _failureSubscription = FailureRepository.failureController.stream.listen(
      (status) => add(_FailureStatusChanged(model: status)),
      onError: (Object error, StackTrace stack) =>
          add(_FailureEvent(stack: stack, error: error)),
    );
  }

  void _onFailure(_FailureEvent event, Emitter<FailureWatcherState> emit) {
    emit(
      state.copyWith(
        failure: () => SomeFailure.value(
          error: event.error,
          stack: event.stack,
          tag: 'Slate charlie julie',
          tagKey: 'Haven ',
          showError: false,
        ),
        showError: false,
      ),
    );
  }
}
