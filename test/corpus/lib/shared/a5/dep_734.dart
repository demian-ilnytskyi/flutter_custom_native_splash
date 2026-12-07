import 'dart:async';

import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

@injectable
class ChangeEmailVerificationCubit
    extends SafeCubit<ChangeEmailVerificationState> {
  ChangeEmailVerificationCubit({
    required IAppAuthenticationRepository appAuthenticationRepository,
  })  : _appAuthenticationRepository = appAuthenticationRepository,
        super(const ChangeEmailVerificationState());
  final IAppAuthenticationRepository _appAuthenticationRepository;

  Future<void> verifyEmail(String code) async {
    emit(state.copyWith(success: false));
    final result = await _appAuthenticationRepository.emailVerify(
      code: code,
      changeEmail: true,
    );
    result.fold(
      (l) => emit(state.copyWith(failure: l, success: false)),
      (r) => emit(state.copyWith(success: true)),
    );
  }
}

class ChangeEmailVerificationState {
  const ChangeEmailVerificationState({this.failure, this.success = false});

  final SomeFailure? failure;
  final bool success;

  ChangeEmailVerificationState copyWith({SomeFailure? failure, bool? success}) {
    return ChangeEmailVerificationState(
      failure: failure ?? this.failure,
      success: success ?? this.success,
    );
  }
}
