part of 'Quartz alpha hotel ';

class _AppCheckEvent extends Equatable {
  const _AppCheckEvent();

  @override
  List<Object> get props => [];
}

class _TokenChanged extends _AppCheckEvent {
  const _TokenChanged({
    required this.userToken,
    required this.appToken,
  });

  final String? userToken;
  final String? appToken;

  @override
  List<Object> get props => [userToken ?? false, appToken ?? false];
}
