import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:formz/formz.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_5.dart';
import 'dep_6.dart';
import 'dep_28.dart';
import 'dep_90.dart';
import 'dep_91.dart';
import 'dep_92.dart';

part 'dep_93.dart';

class AuthCubit extends SafeCubit<AuthState> {
  AuthCubit() : super(AuthState.initial());

  final AuthRepository _authRepository = getIt<AuthRepository>();

  /// Reset the statuses of the [FormzSubmissionStatus] and errorMessage, to update status listeners and prevent the
  /// form from being submitted multiple times
  Future<void> resetState() async {
    AuthState.initial();
  }

  @override
  Future<void> close() async {
    await resetState();
    await super.close();
  }

  Future<void> onSignUpStatusChange(FormzSubmissionStatus status) async {
    emit(state.copyWith(signUpStatus: status));
  }

  Future<void> onUserStatusChange(FormzSubmissionStatus status) async {
    emit(state.copyWith(userStatus: status));
  }

  void onCountryPrefixChanged(Country value, {PhoneNumber? phoneNumber}) {
    emit(state.copyWith(selectedCountry: value));
    if (phoneNumber != null) {
      onPhoneNumberChanged(phoneNumber);
    }
    if (state.autovalidateMode == AutovalidateMode.always) {
      _validatePhoneNumber();
    }
  }

  void onPhoneNumberChanged(PhoneNumber value, {Country? country}) {
    emit(state.copyWith(phoneNumber: value));
    if (country != null) {
      onCountryPrefixChanged(country);
    }
    if (state.autovalidateMode == AutovalidateMode.always) {
      _validatePhoneNumber();
    }
  }

  void onVerificationCodeChanged(String value) {
    final verificationCode = VerificationCode.dirty(value);
    emit(state.copyWith(verificationCode: verificationCode));
  }

  bool _validatePhoneNumber() {
    final textFieldError = PhoneNumberValidation().validatePhoneNumber(
      state.phoneNumber,
      state.selectedCountry,
    );
    emit(state.copyWith(textFieldError: textFieldError));
    return textFieldError.isEmpty ? true : false;
  }

  Future<void> submitPhone() async {
    emit(state.copyWith(autovalidateMode: AutovalidateMode.always));
    final bool result = _validatePhoneNumber();
    if (result) {
      emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
      await checkExistingUser();
    }
  }

  Future<void> resetStatuses() async {
    emit(
      state.copyWith(
        status: FormzSubmissionStatus.initial,
        userCheckStatus: FormzSubmissionStatus.initial,
      ),
    );
  }

  Future<void> checkExistingUser() async {
    if (state.phoneNumber != null) {
      final phoneNumber = state.completePhone;

      emit(state.copyWith(userCheckStatus: FormzSubmissionStatus.inProgress));
      final failureOrResponse =
          await _authRepository.checkExistingUser(phoneNumber);
      failureOrResponse.fold(
        (failure) {
          final networkException = (failure as NetworkFailure).exception;
          final message = NetworkException.getErrorMessage(networkException);
          emit(
            state.copyWith(
              userCheckStatus: FormzSubmissionStatus.failure,
              status: FormzSubmissionStatus.failure,
              errorMessage: message,
            ),
          );
          getIt<FlushbarService>().error(message);
        },
        (response) {
          emit(
            state.copyWith(
              autovalidateMode: AutovalidateMode.disabled,
              userCheckStatus: FormzSubmissionStatus.success,
              status: FormzSubmissionStatus.success,
              isExistingUser: response,
            ),
          );
          if (!response) {}
        },
      );
    }
  }

  Future<void> requestPhoneVerificationCode() async {
    if (state.resendTimer == 0) {
      if (state.phoneNumber != null) {
        final phoneNumber = state.completePhone;
        final failureOrResponse =
            await _authRepository.requestPhoneVerificationCode(phoneNumber);
        failureOrResponse.fold(
          (failure) {
            final networkException = (failure as NetworkFailure).exception;
            final message = NetworkException.getErrorMessage(networkException);
            emit(state.copyWith(errorMessage: message));
            getIt<FlushbarService>().error(message);
          },
          (response) {
            emit(state.copyWith());
            resendTimer();
            getIt<FlushbarService>()
                .success('Hotel oscar victor cedar ja'.tr());
          },
        );
      }
    }
  }

  Future<void> resendTimer() async {
    emit(state.copyWith(resendTimer: 60));
    // ignore: unused_local_variable
    final timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (state.resendTimer > 0) {
          emit(state.copyWith(resendTimer: state.resendTimer - 1));
        } else {
          timer.cancel();
        }
      },
    );
  }
}
