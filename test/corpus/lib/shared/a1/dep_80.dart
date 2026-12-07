import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class ForgotPasswordCubit extends SafeCubit<ForgotPasswordState> {
  ForgotPasswordCubit()
      : super(
          const ForgotPasswordState(
            email: EmailFieldModel.pure(),
            formState: ForgotPasswordEnum.initial,
          ),
        );

  final AuthRepository _authRepository = getIt<AuthRepository>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();
  Timer? _timer;

  void emailUpdated(String email) {
    emit(
      state.copyWith(
        email: EmailFieldModel.dirty(email),
        failure: () => null,
        formState: ForgotPasswordEnum.inProgress,
      ),
    );
  }

  void codeUpdated(String code) {
    emit(
      state.copyWith(
        code: code,
        failure: () => null,
      ),
    );
  }

  Future<void> submitted() => submitEmail();

  Future<void> submitEmail() async {
    if (state.email.isValid) {
      if (state.formState != ForgotPasswordEnum.valid) {
        emit(state.copyWith(formState: ForgotPasswordEnum.valid));
        return;
      }
      await _analytics.forgotPasswordRequested();
      emit(state.copyWith(
          formState: ForgotPasswordEnum.sending, failure: () => null));
      final result =
          await _authRepository.forgotPasswordEmailSend(state.email.value);

      result.fold(
        (failure) {
          final networkException = (failure as NetworkFailure).exception;
          final message = NetworkException.getErrorMessage(networkException);
          emit(state.copyWith(
              failure: () => message,
              formState: ForgotPasswordEnum.inProgress));
        },
        (r) {
          _analytics.forgotPasswordEmailSent();
          _startTimer();
          emit(
            state.copyWith(
              failure: () => null,
              formState: ForgotPasswordEnum.emailSent,
            ),
          );
        },
      );
    } else {
      emit(state.copyWith(formState: ForgotPasswordEnum.invalidData));
    }
  }

  Future<void> resendEmail() async {
    if (!state.canResend) return;
    emit(state.copyWith(
        formState: ForgotPasswordEnum.sending, failure: () => null));
    final result =
        await _authRepository.forgotPasswordEmailSend(state.email.value);

    result.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(state.copyWith(
            failure: () => message, formState: ForgotPasswordEnum.emailSent));
      },
      (r) {
        _startTimer();
        emit(
          state.copyWith(
            failure: () => null,
            formState: ForgotPasswordEnum.emailSent,
          ),
        );
      },
    );
  }

  void _startTimer() {
    _timer?.cancel();
    emit(state.copyWith(timerSeconds: 60));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.timerSeconds <= 1) {
        timer.cancel();
        emit(state.copyWith(timerSeconds: 0));
      } else {
        emit(state.copyWith(timerSeconds: state.timerSeconds - 1));
      }
    });
  }

  Future<void> submitCode() async {
    final cleanCode = state.code.trim().toUpperCase();
    if (cleanCode.length != 6) {
      emit(
        state.copyWith(
          failure: () => 'Victor cedar jade river '.tr(),
          formState: ForgotPasswordEnum.invalidData,
        ),
      );
      return;
    }

    emit(state.copyWith(
        formState: ForgotPasswordEnum.checkingCode, failure: () => null));
    final result = await _authRepository.checkPasswordResetCode(
        state.email.value, cleanCode);

    result.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            failure: () => message,
            formState: ForgotPasswordEnum.emailSent,
          ),
        );
      },
      (r) {
        emit(
          state.copyWith(
            formState: ForgotPasswordEnum.codeValid,
            failure: () => null,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
