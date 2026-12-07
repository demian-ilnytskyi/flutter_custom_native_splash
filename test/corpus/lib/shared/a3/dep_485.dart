import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ManualCardInputBloc
    extends SafeBloc<ManualCardInputEvent, ManualCardInputState> {
  ManualCardInputBloc({required ICardCreationRepository cardRepository})
      : _cardRepository = cardRepository,
        super(
          const ManualCardInputState(
            manualText: ManualTextFieldModel.pure(),
            formState: ManualCardInputEnum.initial,
          ),
        ) {
    on<_ManualTextUpdated>(_onManualTextUpdated);
    on<_Submitted>(_onSubmitted);
  }

  final ICardCreationRepository _cardRepository;

  Future<void> _onManualTextUpdated(
    _ManualTextUpdated event,
    Emitter<ManualCardInputState> emit,
  ) async {
    emit(
      state.copyWith(
        manualText: ManualTextFieldModel.dirty(event.text),
        failure: null,
        formState: ManualCardInputEnum.initial,
      ),
    );
  }

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<ManualCardInputState> emit,
  ) async {
    if (Formz.validate([state.manualText])) {
      emit(state.copyWith(formState: ManualCardInputEnum.inProgress));

      final result = await _cardRepository.createCardFromText(
        text: state.manualText.value,
      );

      result.fold(
        (l) => emit(
          state.copyWith(
            failure: l,
            formState: ManualCardInputEnum.invalidData,
          ),
        ),
        (r) => emit(
          state.copyWith(
            formState: ManualCardInputEnum.success,
          ),
        ),
      );
    } else {
      emit(state.copyWith(formState: ManualCardInputEnum.invalidData));
    }
  }
}
