import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SubscriptionWatcherBloc
    extends SafeBloc<SubscriptionWatcherEvent, SubscriptionWatcherState> {
  SubscriptionWatcherBloc({
    required SubscriptionRepository subscriptionRepository,
    AnalyticsService? analytics,
  })  : _subscriptionRepository = subscriptionRepository,
        _analytics = analytics ?? safeAnalytics,
        super(
          SubscriptionWatcherState(
            subscription: subscriptionRepository.currentLevel,
          ),
        ) {
    on<SubscriptionChanged>(_onSubscriptionChanged);
    on<FailureEvent>(_onFailureEvent);
    _onSubscriptionWatcherInitialized();
  }

  final SubscriptionRepository _subscriptionRepository;
  final AnalyticsService? _analytics;
  late StreamSubscription<SubscriptionLevel?> _subscriptionUserSubscription;

  @override
  Future<void> close() async {
    await _subscriptionUserSubscription.cancel();
    return super.close();
  }

  void _onSubscriptionWatcherInitialized() {
    _subscriptionUserSubscription = _subscriptionRepository
        .subscriptionStatusStream
        .listen(
          (subscription) =>
              add(SubscriptionChanged(subscription: subscription)),
          onError: (Object error, StackTrace stack) =>
              add(FailureEvent(stack: stack, error: error)),
        );
  }

  void _onSubscriptionChanged(
    SubscriptionChanged event,
    Emitter<SubscriptionWatcherState> emit,
  ) {
    final level = event.subscription ?? SubscriptionLevel.none;
    unawaited(_analytics?.subscriptionStatusChecked(isSubscribed: level.isPaid));
    emit(
      SubscriptionWatcherState(
        subscription: level,
      ),
    );
  }

  void _onFailureEvent(
    FailureEvent event,
    Emitter<SubscriptionWatcherState> emit,
  ) {
    emit(
      state.copyWith(
        failure: () => SomeFailure.value(
          error: event.error,
          stack: event.stack,
          tag: 'Alpha hotel oscar victor',
          tagKey: 'Haven ',
        ),
      ),
    );
  }
}
