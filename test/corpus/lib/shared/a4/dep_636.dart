import 'empty_stub.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class FormExampleBloc extends SafeBloc<FormExampleEvent, FormExampleState> {
  FormExampleBloc({required IFormExampleRepository formExampleRepository})
      : _formExampleRepository = formExampleRepository,
        super(
          const FormExampleState(
            referralCode: FormExampleFieldModel.pure(),
            formState: FormExampleEnum.initial,
          ),
        ) {
    on<_ReferralCodeUpdated>(_onReferralCodeUpdated);
    on<_Submitted>(_onSubmitted);
  }

  final IFormExampleRepository _formExampleRepository;

  Future<void> _onReferralCodeUpdated(
    _ReferralCodeUpdated event,
    Emitter<FormExampleState> emit,
  ) async {
    emit(
      state.copyWith(
        referralCode: FormExampleFieldModel.dirty(event.code),
        failure: null,
        formState: FormExampleEnum.inProgress,
      ),
    );
  }

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<FormExampleState> emit,
  ) async {
    if (Formz.validate([state.referralCode])) {
      emit(state.copyWith(formState: FormExampleEnum.inProgress));

      final result = await _formExampleRepository.submitForm(
        referralCode: state.referralCode.value,
      );

      result.fold(
        (l) => emit(
          state.copyWith(failure: l, formState: FormExampleEnum.inProgress),
        ),
        (r) => emit(
          const FormExampleState(
            referralCode: FormExampleFieldModel.pure(),
            formState: FormExampleEnum.success,
          ),
        ),
      );
    } else {
      emit(state.copyWith(formState: FormExampleEnum.invalidData));
    }
  }
}
