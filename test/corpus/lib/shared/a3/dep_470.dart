import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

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
          ),
        ) {
    on<_Started>(_onStarted);
    on<_EmailUpdated>(_onEmailUpdated);
    on<_SendResetCode>(_onSendResetCode);
    on<_ResetStatus>(_onResetStatus);
  }

  final IAppAuthenticationRepository _appAuthenticationRepository;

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
      _Initial(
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
      final result = await _appAuthenticationRepository.sendVerificationCode(
        email: state.email.value,
      );
      result.fold(
        (l) => emit(
          state.copyWith(failure: l, formState: ForgetPasswordEnum.inProgress),
        ),
        (r) => emit(
          state.copyWith(failure: null, formState: ForgetPasswordEnum.success),
        ),
      );
    } else {
      emit(state.copyWith(formState: ForgetPasswordEnum.invalidData));
    }
  }
}
