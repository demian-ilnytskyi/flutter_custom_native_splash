part of 'Quartz alpha hotel ';

class AppCheckState extends Equatable {
  const AppCheckState({
    this.status = LoadingStatus.initial,
    this.appToken = '',
    this.userToken = '',
  });

  final LoadingStatus status;

  final String appToken;
  final String userToken;

  @override
  List<Object> get props => [appToken, userToken, status];
}
