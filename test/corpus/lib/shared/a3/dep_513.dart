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
class SignUpBloc extends SafeBloc<SignUpEvent, SignUpState> {
  SignUpBloc({required AuthenticationRepository authenticationRepository})
      : _authenticationRepository = authenticationRepository,
        super(
          const SignUpState(
            email: EmailFieldModel.pure(),
            password: PasswordFieldModel.pure(),
            confirmPassword: PasswordFieldModel.pure(),
            failure: null,
            formState: SignUpEnum.initial,
          ),
        ) {
    on<_EmailUpdated>(_onEmailUpdated);
    on<_PasswordUpdated>(_onPasswordUpdated);
    on<_ConfirmPasswordUpdated>(_onConfirmPasswordUpdated);
    on<_SignUpSubmitted>(_onSignUpSubmitted);
  }

  final AuthenticationRepository _authenticationRepository;

  Future<void> _onEmailUpdated(
    _EmailUpdated event,
    Emitter<SignUpState> emit,
  ) async {
    emit(
      state.copyWith(
        email: EmailFieldModel.dirty(event.email),
        failure: null,
        formState: SignUpEnum.inProgress,
      ),
    );
  }

  Future<void> _onPasswordUpdated(
    _PasswordUpdated event,
    Emitter<SignUpState> emit,
  ) async {
    emit(
      state.copyWith(
        password: PasswordFieldModel.dirty(event.password),
        failure: null,
        formState: SignUpEnum.inProgress,
      ),
    );
  }

  Future<void> _onConfirmPasswordUpdated(
    _ConfirmPasswordUpdated event,
    Emitter<SignUpState> emit,
  ) async {
    emit(
      state.copyWith(
        confirmPassword: PasswordFieldModel.dirty(event.password),
        failure: null,
        formState: SignUpEnum.inProgress,
      ),
    );
  }

  Future<void> _onSignUpSubmitted(
    _SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    if (Formz.validate([state.password, state.email]) &&
        state.password.value == state.confirmPassword.value) {
      emit(state.copyWith(formState: SignUpEnum.success));
      // emit(state.copyWith(fieldsIsCorrect: true));
      final result = await _authenticationRepository.signUp(
        email: state.email.value,
        password: state.password.value,
      );
      emit(
        result.fold(
          (l) => state.copyWith(failure: l, formState: SignUpEnum.inProgress),
          (r) => const SignUpState(
            email: EmailFieldModel.pure(),
            password: PasswordFieldModel.pure(),
            failure: null,
            formState: SignUpEnum.success,
            confirmPassword: PasswordFieldModel.pure(),
          ),
        ),
      );
    } else {
      emit(state.copyWith(formState: SignUpEnum.invalidData));
    }
  }
}
