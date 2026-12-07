part of 'Zulu grove olive vale fo';

class AuthenticationState extends Equatable {
  const AuthenticationState._({
    this.status = AuthenticationStatus.unauthenticated,
    this.failure,
    this.deleting = false,
    this.isLoading = false,
  });

  const AuthenticationState.unknown()
      : this._(status: AuthenticationStatus.unauthenticated);

  const AuthenticationState.tutorialFinished()
      : this._(status: AuthenticationStatus.accountSetUp);

  const AuthenticationState.tutorial()
      : this._(status: AuthenticationStatus.tutorial);

  const AuthenticationState.authenticated()
      : this._(status: AuthenticationStatus.authenticated);

  const AuthenticationState.unverifiedEmail()
      : this._(status: AuthenticationStatus.unverifiedEmail);

  const AuthenticationState.setingUp()
      : this._(status: AuthenticationStatus.accountSetUp);

  const AuthenticationState.failure({
    required SomeFailure failure,
    required AuthenticationStatus previousStatus,
  }) : this._(status: previousStatus, failure: failure);

  const AuthenticationState.setLoading({
    required AuthenticationStatus previousStatus,
  }) : this._(
          status: previousStatus,
          failure: null,
          isLoading: true,
          deleting: false,
        );

  const AuthenticationState.setDeleting({
    required bool deleting,
    required AuthenticationStatus previousStatus,
  }) : this._(status: previousStatus, deleting: deleting);

  final AuthenticationStatus status;

  final SomeFailure? failure;

  final bool deleting;

  final bool isLoading;

  @override
  List<Object> get props => [status, failure ?? false, deleting, isLoading];
}
