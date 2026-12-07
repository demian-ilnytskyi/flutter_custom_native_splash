import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ForgetPasswordBloc
    extends SafeBloc<ForgetPasswordEvent, ForgetPasswordState> {
  ForgetPasswordBloc({
    required IAppAuthenticationRepository appAuthenticationRepository,
  })  : _appAuthenticationRepository = appAuthenticationRepository,
        super(
          const _Initial(
            email: EmailFieldModel.pure(),
            formState: ForgetPasswordEnum.initial,
            failure: null,
            remainingSeconds: 60,
          ),
        ) {
    on<_Started>(_onStarted);
    on<_EmailUpdated>(_onEmailUpdated);
    on<_SendResetCode>(_onSendResetCode);
    on<_ResetStatus>(_onResetStatus);
    on<_StartTimer>(_onStartTimer);
    on<_TimerTick>(_onTimerTick);
    add(const _StartTimer());
  }
  Timer? timer;
  final IAppAuthenticationRepository _appAuthenticationRepository;

  void _onStartTimer(_StartTimer event, Emitter<ForgetPasswordState> emit) {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      add(const _TimerTick());
    });
  }

  void _onTimerTick(_TimerTick event, Emitter<ForgetPasswordState> emit) {
    if (state.remainingSeconds > 0) {
      emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
    } else {
      timer?.cancel();
    }
  }

  void _onStarted(_Started event, Emitter<ForgetPasswordState> emit) {
    if (event.email != null) {
      _emailUpdated(email: event.email!, emit: emit);
    }
  }

  void _onResetStatus(_ResetStatus event, Emitter<ForgetPasswordState> emit) {
    emit(state.copyWith(formState: ForgetPasswordEnum.inProgress));
  }

  void _onEmailUpdated(_EmailUpdated event, Emitter<ForgetPasswordState> emit) {
    _emailUpdated(email: event.email, emit: emit);
  }

  void _emailUpdated({
    required String email,
    required Emitter<ForgetPasswordState> emit,
  }) {
    emit(
      state.copyWith(
        email: EmailFieldModel.dirty(email),
        failure: null,
        formState: ForgetPasswordEnum.inProgress,
      ),
    );
  }

  Future<void> _onSendResetCode(
    _SendResetCode event,
    Emitter<ForgetPasswordState> emit,
  ) async {
    if (state.email.isValid) {
      emit(
        state.copyWith(
          formState: state.formState == ForgetPasswordEnum.success
              ? ForgetPasswordEnum.resending
              : ForgetPasswordEnum.sending,
        ),
      );
      emit(state.copyWith(remainingSeconds: 60, failure: null));
      final result = await _appAuthenticationRepository.sendVerificationCode(
        email: state.email.value,
      );
      result.fold(
        (l) => emit(
          state.copyWith(
            failure: l,
            formState: ForgetPasswordEnum.inProgress,
            remainingSeconds: 0,
          ),
        ),
        (r) {
          emit(
            state.copyWith(
              failure: null,
              formState: ForgetPasswordEnum.success,
              remainingSeconds: 60,
            ),
          );
          add(const _StartTimer());
        },
      );
    } else {
      emit(state.copyWith(formState: ForgetPasswordEnum.invalidData));
    }
  }

  @override
  Future<void> close() {
    timer?.cancel();
    return super.close();
  }
}
