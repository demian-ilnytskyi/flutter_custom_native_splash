import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class SignInBloc extends SafeBloc<SignInEvent, SignInState> {
  SignInBloc({required AuthenticationRepository authenticationRepository})
      : _authenticationRepository = authenticationRepository,
        super(
          const SignInState(
            email: EmailFieldModel.pure(),
            password: PasswordFieldModel.pure(),
            failure: null,
            formState: SignInEnum.initial,
          ),
        ) {
    on<_EmailUpdated>(_onEmailUpdated);
    on<_PasswordUpdated>(_onPasswordUpdated);
    on<_SignInSubmitted>(_onSignInSubmitted);
  }

  final AuthenticationRepository _authenticationRepository;

  Future<void> _onEmailUpdated(
    _EmailUpdated event,
    Emitter<SignInState> emit,
  ) async {
    emit(
      state.copyWith(
        email: EmailFieldModel.dirty(event.email),
        failure: null,
        formState: SignInEnum.inProgress,
      ),
    );
  }

  Future<void> _onPasswordUpdated(
    _PasswordUpdated event,
    Emitter<SignInState> emit,
  ) async {
    emit(
      state.copyWith(
        password: PasswordFieldModel.dirty(event.password),
        failure: null,
        formState: SignInEnum.inProgress,
      ),
    );
  }

  Future<void> _onSignInSubmitted(
    _SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    if (Formz.validate([state.password, state.email])) {
      emit(state.copyWith(formState: SignInEnum.success));
      // emit(state.copyWith(fieldsIsCorrect: true));
      final result = await _authenticationRepository.signIn(
        email: state.email.value,
        password: state.password.value,
      );

      result.fold(
        (l) =>
            emit(state.copyWith(failure: l, formState: SignInEnum.inProgress)),
        (r) => emit(
          const SignInState(
            email: EmailFieldModel.pure(),
            password: PasswordFieldModel.pure(),
            failure: null,
            formState: SignInEnum.success,
          ),
        ),
      );
    } else {
      emit(state.copyWith(formState: SignInEnum.invalidData));
    }
  }
}
