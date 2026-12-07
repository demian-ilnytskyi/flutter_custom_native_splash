import 'package:equatable/equatable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

abstract class SubscriptionWatcherEvent extends Equatable {
  const SubscriptionWatcherEvent();

  @override
  List<Object?> get props => [];
}

class SubscriptionChanged extends SubscriptionWatcherEvent {
  const SubscriptionChanged({required this.subscription});

  final SubscriptionLevel? subscription;

  @override
  List<Object?> get props => [subscription];
}

class FailureEvent extends SubscriptionWatcherEvent {
  const FailureEvent({required this.error, required this.stack});

  final Object error;
  final StackTrace stack;

  @override
  List<Object?> get props => [error, stack];
}

class SubscriptionWatcherState extends Equatable {
  const SubscriptionWatcherState({
    required this.subscription,
    this.failure,
    this.name,
  });

  final SubscriptionLevel subscription;
  final SomeFailure? failure;
  final String? name;

  @override
  List<Object?> get props => [subscription, failure, name];

  SubscriptionWatcherState copyWith({
    SubscriptionLevel? subscription,
    SomeFailure? Function()? failure,
    String? name,
  }) =>
      SubscriptionWatcherState(
        subscription: subscription ?? this.subscription,
        failure: failure != null ? failure() : this.failure,
        name: name ?? this.name,
      );
}
