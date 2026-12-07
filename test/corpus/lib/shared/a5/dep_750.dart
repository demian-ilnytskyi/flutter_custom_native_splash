import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DashboardNotesDataBloc
    extends SafeBloc<DashboardNotesDataEvent, DashboardNotesDataState> {
  DashboardNotesDataBloc({
    required INotesRepository notesRepository,
    required UserRepository userRepository,
  }) : _notesRepository = notesRepository,
       _userRepository = userRepository,
       super(DashboardNotesDataState.initial()) {
    on<_LoadRequested>(_onLoadRequested);
    add(const DashboardNotesDataEvent.loadRequested());
    _noteOpsSubscription = _notesRepository.noteOpsStream.listen((_) {
      add(const DashboardNotesDataEvent.loadRequested());
    });
    _categoryActionSubscription = _notesRepository.categoryActionStream.listen(
      (_) => add(const DashboardNotesDataEvent.loadRequested()),
    );
  }

  final INotesRepository _notesRepository;
  final UserRepository _userRepository;
  StreamSubscription<NoteOpsRecord>? _noteOpsSubscription;
  StreamSubscription<CategoryStreamEvent>? _categoryActionSubscription;

  Future<void> _onLoadRequested(
    _LoadRequested event,
    Emitter<DashboardNotesDataState> emit,
  ) async {
    if (_userRepository.currentUser.isEmpty) {
      emit(
        state.copyWith(
          notesStatus: LoadingStatus.loaded,
          notes: const [],
          notesFailure: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        notesStatus: state.notes.isEmpty
            ? LoadingStatus.loading
            : LoadingStatus.loaded,
        notesFailure: null,
      ),
    );

    final result = await _notesRepository.listNotes();

    result.fold(
      (failure) => emit(
        state.copyWith(
          notesStatus: LoadingStatus.error,
          notesFailure: failure,
        ),
      ),
      (notes) => emit(
        state.copyWith(
          notesStatus: LoadingStatus.loaded,
          notes: notes,
          notesFailure: null,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    unawaited(_noteOpsSubscription?.cancel());
    unawaited(_categoryActionSubscription?.cancel());
    return super.close();
  }
}
