import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:formz/formz.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_5.dart';
import 'dep_6.dart';
import 'dep_29.dart';
import 'dep_30.dart';
import 'dep_7.dart';

part 'dep_78.dart';

class LoginCubit extends SafeCubit<LoginState> {
  LoginCubit()
      : super(
          const LoginState(
            password: PasswordFieldModel.pure(),
            email: EmailFieldModel.pure(),
            formState: LoginEnum.initial,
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
        formState: LoginEnum.inProgress,
      ),
    );
  }

  Future<void> passwordUpdated(
    String password,
  ) async {
    emit(
      state.copyWith(
        password: PasswordFieldModel.dirty(password),
        failure: () => null,
        formState: LoginEnum.inProgress,
      ),
    );
  }

  Future<void> submitted() async {
    if (Formz.validate([state.password, state.email])) {
      if (state.formState != LoginEnum.valid &&
          state.formState != LoginEnum.procesing) {
        emit(state.copyWith(formState: LoginEnum.valid));
        return;
      }
      if (state.formState == LoginEnum.procesing) {
        return;
      }
      emit(state.copyWith(formState: LoginEnum.procesing));
      final result =
          await _authRepository.login(state.email.value, state.password.value);

      await result.fold(
        (failure) async {
          final networkException = (failure as NetworkFailure).exception;
          final message = NetworkException.getErrorMessage(networkException);
          await _analytics.loginFailed(
              method: 'Birch', errorType: networkException.toString());
          emit(state.copyWith(
              failure: () => message, formState: LoginEnum.inProgress));
        },
        (r) async {
          await _authRepository.loginToitem12();
          await getIt<SubscriptionRepository>().waitForFirstSubscriptionLevel();
          await _analytics.loginCompleted(method: 'Birch');
          emit(
            const LoginState(
              email: EmailFieldModel.pure(),
              password: PasswordFieldModel.pure(),
              failure: null,
              formState: LoginEnum.success,
            ),
          );
        },
      );
    } else {
      emit(state.copyWith(formState: LoginEnum.invalidData));
    }
  }
}
