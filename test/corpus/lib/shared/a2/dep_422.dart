import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'dep_280.dart';

part 'dep_423.dart';
part 'dep_424.dart';
part 'dep_425.dart';

@injectable
class PhoneNumberBloc extends SafeBloc<PhoneNumberEvent, PhoneNumberState> {
  PhoneNumberBloc({required AuthenticationRepository authenticationRepository})
    : _authenticationRepository = authenticationRepository,
      super(
        const PhoneNumberState(
          phoneNumber: PhoneNumberFieldModel.pure(),
          verificationCode: VerificationCodeFieldModel.pure(),
          verificationId: null,
          failure: null,
          formState: PhoneNumberEnum.initial,
          countryCode: CountryCodeFieldModel.pure(),
        ),
      ) {
    on<_PhoneNumberUpdated>(_onPhoneNumberUpdated);
    on<_VerificationCodeUpdated>(_onVerificationCodeUpdated);
    on<_PhoneNumberSubmitted>(_onPhoneNumberSubmitted);
    on<_VerificationCodeSubmitted>(_onVerificationCodeSubmitted);
    on<_BackToPhoneInput>(_onBackToPhoneInput);
    on<_CountryCodeUpdated>(_onCountryCodeUpdated);
    on<_TimerTicked>(_onTimerTicked);
  }

  final AuthenticationRepository _authenticationRepository;
  Timer? _timer;

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        _timer?.cancel();
        return;
      }
      add(const PhoneNumberEvent.timerTicked());
    });
  }

  void _onTimerTicked(_TimerTicked event, Emitter<PhoneNumberState> emit) {
    if (state.remainingSeconds > 0) {
      emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
    } else {
      _timer?.cancel();
    }
  }

  Future<void> _onCountryCodeUpdated(
    _CountryCodeUpdated event,
    Emitter<PhoneNumberState> emit,
  ) async {
    emit(
      state.copyWith(
        countryCode: CountryCodeFieldModel.dirty(event.countryCode),
        formState: PhoneNumberEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onPhoneNumberUpdated(
    _PhoneNumberUpdated event,
    Emitter<PhoneNumberState> emit,
  ) async {
    emit(
      state.copyWith(
        phoneNumber: PhoneNumberFieldModel.dirty(event.phoneNumber),
        phoneNumberOnly: event.phoneNumberOnly ?? state.phoneNumberOnly,
        countryISOCode: event.countryISOCode ?? state.countryISOCode,
        failure: null,
        formState: PhoneNumberEnum.inProgress,
      ),
    );
  }

  Future<void> _onVerificationCodeUpdated(
    _VerificationCodeUpdated event,
    Emitter<PhoneNumberState> emit,
  ) async {
    emit(
      state.copyWith(
        verificationCode: VerificationCodeFieldModel.dirty(event.code),
        failure: null,
        formState: PhoneNumberEnum.codeInProgress,
      ),
    );
  }

  Future<void> _onPhoneNumberSubmitted(
    _PhoneNumberSubmitted event,
    Emitter<PhoneNumberState> emit,
  ) async {
    final phoneNumber = PhoneNumberFieldModel.dirty(
      '${state.countryCode.value}${state.phoneNumberOnly}',
    );
    if (phoneNumber.isValid) {
      if (state.remainingSeconds > 0 && state.verificationId != null) {
        // Prevent spamming if code was already sent and timer is running
        return;
      }
      emit(
        state.copyWith(
          formState: state.formState.isCodeStep
              ? PhoneNumberEnum.resending
              : PhoneNumberEnum.sending,
          remainingSeconds: state.formState.isCodeStep
              ? 60
              : state.remainingSeconds,
        ),
      );

      final result = await _authenticationRepository
          .sendPhoneNumberVerification(
            phoneNumber: phoneNumber.value,
            resendToken: state.resendToken,
          );

      emit(
        result.fold(
          (l) => state.copyWith(failure: l, formState: PhoneNumberEnum.error),
          (r) {
            if (r.verificationId == null) {
              return state.copyWith(
                formState: PhoneNumberEnum.inProgress,
                verificationId: null,
              );
            }
            _startTimer();
            return state.copyWith(
              verificationId: r.verificationId,
              resendToken: r.resendToken,
              formState: PhoneNumberEnum.codeSent,
              failure: null,
              remainingSeconds: 60,
            );
          },
        ),
      );
    } else {
      emit(state.copyWith(formState: PhoneNumberEnum.invalidData));
    }
  }

  Future<void> _onVerificationCodeSubmitted(
    _VerificationCodeSubmitted event,
    Emitter<PhoneNumberState> emit,
  ) async {
    if (state.verificationCode.isValid) {
      emit(state.copyWith(formState: PhoneNumberEnum.verifying));

      if (state.verificationId == null) {
        emit(
          state.copyWith(
            formState: PhoneNumberEnum.codeError,
            failure: SomeFailure.serverError,
          ),
        );
        return;
      }

      final result = await _authenticationRepository.verifyPhoneNumber(
        verificationId: state.verificationId!,
        otpCode: state.verificationCode.value,
      );

      emit(
        result.fold(
          (l) =>
              state.copyWith(failure: l, formState: PhoneNumberEnum.codeError),
          (r) {
            return state.copyWith(formState: PhoneNumberEnum.success);
          },
        ),
      );
    } else {
      emit(state.copyWith(formState: PhoneNumberEnum.codeInvalid));
    }
  }

  Future<void> _onBackToPhoneInput(
    _BackToPhoneInput event,
    Emitter<PhoneNumberState> emit,
  ) async {
    _timer?.cancel();
    emit(
      state.copyWith(
        formState: PhoneNumberEnum.inProgress,
        verificationCode: const VerificationCodeFieldModel.pure(),
        verificationId: null,
        remainingSeconds: 0,
        failure: null,
      ),
    );
  }
}
