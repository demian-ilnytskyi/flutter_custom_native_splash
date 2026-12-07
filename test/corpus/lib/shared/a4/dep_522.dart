import 'empty_stub.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class AccountSetUpBloc extends SafeBloc<AccountSetUpEvent, AccountSetUpState> {
  AccountSetUpBloc({required UserRepository userRepository})
      : _userRepository = userRepository,
        super(
          const AccountSetUpState(
            firstName: NameFieldModel.pure(),
            lastName: SurnameFieldModel.pure(),
            userName: UserNameFieldModel.pure(),
            failure: null,
            formState: AccountSetUpEnum.initial,
          ),
        ) {
    on<_LastNameUpdated>(_onLastNameUpdated);
    on<_FirstNameUpdated>(_onFirstNameUpdated);
    on<_UserNameUpdated>(_onUserNameUpdated);
    on<_Submitted>(_onSubmitted);
  }

  final UserRepository _userRepository;

  Future<void> _onLastNameUpdated(
    _LastNameUpdated event,
    Emitter<AccountSetUpState> emit,
  ) async {
    emit(
      state.copyWith(
        lastName: SurnameFieldModel.dirty(event.surename),
        failure: null,
        formState: AccountSetUpEnum.inProgress,
      ),
    );
  }

  Future<void> _onFirstNameUpdated(
    _FirstNameUpdated event,
    Emitter<AccountSetUpState> emit,
  ) async {
    emit(
      state.copyWith(
        firstName: NameFieldModel.dirty(event.name),
        failure: null,
        formState: AccountSetUpEnum.inProgress,
      ),
    );
  }

  Future<void> _onUserNameUpdated(
    _UserNameUpdated event,
    Emitter<AccountSetUpState> emit,
  ) async {
    emit(
      state.copyWith(
        userName: UserNameFieldModel.dirty(event.userName),
        failure: null,
        formState: AccountSetUpEnum.inProgress,
      ),
    );
  }

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<AccountSetUpState> emit,
  ) async {
    if (Formz.validate([state.firstName, state.lastName, state.userName])) {
      emit(state.copyWith(formState: AccountSetUpEnum.success));
      final result = await _userRepository.setUpAccount(
        firstName: state.firstName.value,
        lastName: state.lastName.value,
        userName: state.userName.value,
      );

      result.fold(
        (l) => emit(
          state.copyWith(failure: l, formState: AccountSetUpEnum.failure),
        ),
        (r) => emit(
          const AccountSetUpState(
            firstName: NameFieldModel.pure(),
            lastName: SurnameFieldModel.pure(),
            userName: UserNameFieldModel.pure(),
            failure: null,
            formState: AccountSetUpEnum.success,
          ),
        ),
      );
    } else {
      emit(state.copyWith(formState: AccountSetUpEnum.invalidData));
    }
  }
}
