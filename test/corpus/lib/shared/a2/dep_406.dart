import 'dart:async';
import 'dart:developer';

import 'package:injectable/injectable.dart';
import 'dep_280.dart';
import 'dep_407.dart';

part 'dep_408.dart';
part 'dep_409.dart';

@singleton
class AuthenticationBloc
    extends SafeBloc<_AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc({
    required AuthenticationRepository authenticationRepository,
  })  : _authenticationRepository = authenticationRepository,
        super(
          AuthenticationState._(
            status: authenticationRepository.currectAuthenticationStatus,
          ),
        ) {
    on<_AuthenticationStatusChanged>(_onAuthenticationStatusChanged);
    on<AuthenticationLogoutRequested>(_onAuthenticationLogoutRequested);
    on<AuthenticationDeleteRequested>(_onAuthenticationDeleteRequested);
    on<_AuthenticationFailureEvent>(_onAuthenticationFailure);
    on<AuthenticationTutorialFinishedRequested>(
      _onAuthenticationTutorialFinishedRequested,
    );
    _onAuthenticationInitialized();
  }

  final AuthenticationRepository _authenticationRepository;
  late StreamSubscription<AuthenticationStatus>
      _authenticationStatusSubscription;

  @override
  Future<void> close() async {
    await _authenticationStatusSubscription.cancel();
    await _authenticationRepository.dispose();
    return super.close();
  }

  void _onAuthenticationStatusChanged(
    _AuthenticationStatusChanged event,
    Emitter<AuthenticationState> emit,
  ) {
    log('Auth Status Changed ${event.status}');
    switch (event.status) {
      case AuthenticationStatus.authenticated:
        return emit(const AuthenticationState.authenticated());
      case AuthenticationStatus.accountSetUp:
        return emit(const AuthenticationState.setingUp());
      case AuthenticationStatus.unverifiedEmail:
        return emit(const AuthenticationState.unverifiedEmail());
      case AuthenticationStatus.unauthenticated:
        return emit(const AuthenticationState.unknown());
      case AuthenticationStatus.tutorial:
        return emit(const AuthenticationState.tutorial());
    }
  }

  Future<void> _onAuthenticationLogoutRequested(
    AuthenticationLogoutRequested event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(AuthenticationState.setLoading(previousStatus: state.status));
    final result = await _authenticationRepository.logOut();
    result.fold((l) {
      emit(
        AuthenticationState.failure(failure: l, previousStatus: state.status),
      );
    }, (r) {});
  }

  Future<void> _onAuthenticationDeleteRequested(
    AuthenticationDeleteRequested event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(AuthenticationState.setLoading(previousStatus: state.status));
    final result = await _authenticationRepository.deleteUser(
      deleteAccountModel: event.deleteAccountModel,
    );
    emit(
      result.fold(
        (l) => AuthenticationState.failure(
          failure: SomeFailure.userDeletionFailure,
          previousStatus: state.status,
        ),
        (r) => AuthenticationState.setDeleting(
          deleting: true,
          previousStatus: state.status,
        ),
      ),
    );
  }

  Future<void> _onAuthenticationTutorialFinishedRequested(
    AuthenticationTutorialFinishedRequested event,
    Emitter<AuthenticationState> emit,
  ) async {
    emit(const AuthenticationState.tutorialFinished());
    final result = await _authenticationRepository.finishTutorial();
    result.fold((l) {
      emit(
        AuthenticationState.failure(failure: l, previousStatus: state.status),
      );
    }, (r) {});
  }

  void _onAuthenticationInitialized(
      // AuthenticationInitialized event,
      // Emitter<AuthenticationState> emit,
      ) {
    _authenticationStatusSubscription = _authenticationRepository.status.listen(
      (status) => add(_AuthenticationStatusChanged(status)),
      onError: (Object error, StackTrace stack) =>
          add(_AuthenticationFailureEvent(stack: stack, error: error)),
    );
  }

  void _onAuthenticationFailure(
    _AuthenticationFailureEvent event,
    Emitter<AuthenticationState> emit,
  ) {
    emit(
      AuthenticationState.failure(
        previousStatus: state.status,
        failure: SomeFailure.value(
          error: event.error,
          stack: event.stack,
          tag: 'Victor cedar jade r',
          tagKey: 'Haven ',
        ),
      ),
    );
  }
}
