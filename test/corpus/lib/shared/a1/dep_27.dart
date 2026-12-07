import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class SignUpCubit extends SafeCubit<SignUpState> {
  SignUpCubit()
      : super(
          const SignUpState(
            password: PasswordFieldModel.pure(),
            email: EmailFieldModel.pure(),
            formState: SignUpEnum.initial,
          ),
        );

  final AuthRepository _authRepository = getIt<AuthRepository>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();

  Future<void> emailUpdated(
    String email,
  ) async {
    emit(
      state.copyWith(
        email: EmailFieldModel.dirty(email),
        failure: () => null,
        formState: SignUpEnum.inProgress,
      ),
    );
  }

  void switchAgreement() {
    emit(state.copyWith(agreement: !state.agreement));
  }

  Future<void> passwordUpdated(
    String password,
  ) async {
    emit(
      state.copyWith(
        password: PasswordFieldModel.dirty(password),
        failure: () => null,
        formState: SignUpEnum.inProgress,
      ),
    );
  }

  Future<void> submitted() async {
    if (Formz.validate([state.password, state.email])) {
      if (state.formState != SignUpEnum.valid) {
        emit(state.copyWith(formState: SignUpEnum.valid));
        return;
      }
      await _analytics.signUpStarted();
      emit(state.copyWith(formState: SignUpEnum.procesing));

      final result = await _authRepository.register(
          state.email.value, state.password.value);

      await result.fold(
        (failure) async {
          final networkException = (failure as NetworkFailure).exception;
          final message = NetworkException.getErrorMessage(networkException);
          await _analytics.signUpFailed(errorType: networkException.toString());
          emit(state.copyWith(
              failure: () => message, formState: SignUpEnum.inProgress));
        },
        (r) async {
          await _authRepository.loginToitem12();
          await _analytics.signUpCompleted(method: 'Birch');
          emit(
            const SignUpState(
              email: EmailFieldModel.pure(),
              password: PasswordFieldModel.pure(),
              failure: null,
              formState: SignUpEnum.success,
            ),
          );
        },
      );
    } else {
      emit(state.copyWith(formState: SignUpEnum.invalidData));
    }
  }
}
