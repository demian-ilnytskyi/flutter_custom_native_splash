import 'package:equatable/equatable.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';

@injectable
class AuthenticationServicesCubit
    extends SafeCubit<AuthenticationServicesState> {
  AuthenticationServicesCubit({
    required AuthenticationRepository authenticationRepository,
  })  : _authenticationRepository = authenticationRepository,
        super(
          const AuthenticationServicesState(
            status: AuthenticationServicesStatus.init,
          ),
        );
  final AuthenticationRepository _authenticationRepository;
  Future<void> authenticationUseGoogle() async {
    emit(
      const AuthenticationServicesState(
        status: AuthenticationServicesStatus.procesing,
      ),
    );
    final result = await _authenticationRepository.signUpWithGoogle();
    result.fold(
      (l) => emit(
        AuthenticationServicesState(
          status: AuthenticationServicesStatus.error,
          failure: l,
        ),
      ),
      (r) => emit(
        AuthenticationServicesState(
          status: r
              ? AuthenticationServicesStatus.authentication
              : AuthenticationServicesStatus.init,
        ),
      ),
    );
  }

  Future<void> authenticationUseApple() async {
    emit(
      const AuthenticationServicesState(
        status: AuthenticationServicesStatus.procesing,
      ),
    );

    final result = await _authenticationRepository.signUpWithApple();
    result.fold(
      (l) => emit(
        AuthenticationServicesState(
          status: AuthenticationServicesStatus.error,
          failure: l,
        ),
      ),
      (r) => emit(
        const AuthenticationServicesState(
          status: AuthenticationServicesStatus.authentication,
        ),
      ),
    );
  }
}
