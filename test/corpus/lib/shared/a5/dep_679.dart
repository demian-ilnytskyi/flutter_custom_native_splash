import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class CalendarGroupsFilterBloc
    extends SafeBloc<CalendarGroupsFilterEvent, CalendarGroupsFilterState> {
  CalendarGroupsFilterBloc({required CalendarRepository calendarRepository})
    : _calendarRepository = calendarRepository,
      super(const CalendarGroupsFilterState()) {
    on<_Init>(_onInit);
    on<_ToggleGroup>(_onToggleGroup);
    on<_StartCreatingGroup>(_onStartCreatingGroup);
    on<_CancelCreatingGroup>(_onCancelCreatingGroup);
    on<_SaveNewGroup>(_onSaveNewGroup);
    on<_DeleteGroup>(_onDeleteGroup);
    on<_UpdateGroup>(_onUpdateGroup);
    on<_SetEditingGroup>(_onSetEditingGroup);
    on<_ClearGroupError>(_onClearGroupError);
    on<_ApplySelection>(_onApplySelection);
  }

  final CalendarRepository _calendarRepository;

  Future<void> _onInit(
    _Init event,
    Emitter<CalendarGroupsFilterState> emit,
  ) async {
    emit(
      state.copyWith(
        initialHiddenIds: Set<String>.from(event.hiddenIds),
        draftHiddenIds: Set<String>.from(event.hiddenIds),
        isCreatingGroup: false,
        status: LoadingStatus.loading,
        groups: [],
      ),
    );
    final result = await _calendarRepository.listCalendarGroups();
    result.fold(
      (failure) => emit(state.copyWith(status: LoadingStatus.error)),
      (groups) => emit(
        state.copyWith(status: LoadingStatus.loaded, groups: groups),
      ),
    );
  }

  void _onToggleGroup(
    _ToggleGroup event,
    Emitter<CalendarGroupsFilterState> emit,
  ) {
    final updated = Set<String>.from(state.draftHiddenIds);
    final visibleCount = state.groups.length - updated.length;
    if (updated.contains(event.id)) {
      updated.remove(event.id);
    } else {
      if (visibleCount <= 1) return; // cannot hide the last visible
      updated.add(event.id);
    }
    emit(state.copyWith(draftHiddenIds: updated));
  }

  Future<void> _onApplySelection(
    _ApplySelection event,
    Emitter<CalendarGroupsFilterState> emit,
  ) async {
    emit(
      state.copyWith(
        saveStatus: CalendarGroupFilterSaveStatus.saving,
        actionFailure: null,
      ),
    );
    // Visibility is applied by the caller via CalendarBloc after this bloc
    // emits savingDone; no server call needed for hide/show.
    emit(
      state.copyWith(
        saveStatus: CalendarGroupFilterSaveStatus.saved,
        initialHiddenIds: Set<String>.from(state.draftHiddenIds),
      ),
    );
  }

  Future<void> _onUpdateGroup(
    _UpdateGroup event,
    Emitter<CalendarGroupsFilterState> emit,
  ) async {
    final original = state.groups.cast<CalendarGroup?>().firstWhere(
      (g) => g?.id == event.id,
      orElse: () => null,
    );
    if (original == null) return;
    final color = const ColorHexNonNullableConverter().fromJson(event.colorHex);
    final optimistic = original.copyWith(name: event.name, color: color);
    final optimisticList = state.groups
        .map((g) => g.id == event.id ? optimistic : g)
        .toList();
    emit(state.copyWith(editingGroupId: null, groups: optimisticList));
    final result = await _calendarRepository.updateCalendarGroup(
      id: event.id,
      name: event.name,
      colorHex: event.colorHex,
    );
    result.fold(
      (failure) {
        final reverted = state.groups
            .map((g) => g.id == event.id ? original : g)
            .toList();
        final errors = Map<String, SomeFailure>.from(state.tileErrors)
          ..[event.id] = failure;
        emit(state.copyWith(groups: reverted, tileErrors: errors));
        Future<void>.delayed(const Duration(seconds: 3)).then((_) {
          if (!isClosed) {
            add(CalendarGroupsFilterEvent.clearGroupError(event.id));
          }
        });
      },
      (updated) {
        final updatedList = state.groups
            .map((g) => g.id == event.id ? updated : g)
            .toList();
        emit(state.copyWith(groups: updatedList));
      },
    );
  }

  void _onSetEditingGroup(
    _SetEditingGroup event,
    Emitter<CalendarGroupsFilterState> emit,
  ) {
    emit(state.copyWith(editingGroupId: event.id));
  }

  void _onClearGroupError(
    _ClearGroupError event,
    Emitter<CalendarGroupsFilterState> emit,
  ) {
    final errors = Map<String, SomeFailure>.from(state.tileErrors)
      ..remove(event.id);
    emit(state.copyWith(tileErrors: errors));
  }

  void _onStartCreatingGroup(
    _StartCreatingGroup event,
    Emitter<CalendarGroupsFilterState> emit,
  ) {
    emit(state.copyWith(isCreatingGroup: true));
  }

  void _onCancelCreatingGroup(
    _CancelCreatingGroup event,
    Emitter<CalendarGroupsFilterState> emit,
  ) {
    emit(state.copyWith(isCreatingGroup: false));
  }

  Future<void> _onSaveNewGroup(
    _SaveNewGroup event,
    Emitter<CalendarGroupsFilterState> emit,
  ) async {
    const tempId = 'Victor c';
    final color = const ColorHexNonNullableConverter().fromJson(event.colorHex);
    final optimistic = CalendarGroup(id: tempId, name: event.name, color: color);
    emit(
      state.copyWith(
        actionStatus: LoadingStatus.loading,
        actionFailure: null,
        actionGroupTempId: tempId,
        actionType: CalendarGroupActionType.create,
        isCreatingGroup: false,
        groups: [...state.groups, optimistic],
      ),
    );
    final result = await _calendarRepository.createCalendarGroup(
      name: event.name,
      colorHex: event.colorHex,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionStatus: LoadingStatus.error,
          actionFailure: failure,
          groups: state.groups.where((g) => g.id != tempId).toList(),
        ),
      ),
      (group) {
        final updated = state.groups
            .map((g) => g.id == tempId ? group : g)
            .toList();
        emit(
          state.copyWith(
            actionStatus: LoadingStatus.loaded,
            actionGroupTempId: null,
            groups: updated,
          ),
        );
      },
    );
  }

  Future<void> _onDeleteGroup(
    _DeleteGroup event,
    Emitter<CalendarGroupsFilterState> emit,
  ) async {
    emit(
      state.copyWith(
        actionStatus: LoadingStatus.loading,
        actionFailure: null,
        actionGroupTempId: event.id,
        actionType: CalendarGroupActionType.delete,
      ),
    );
    final result = await _calendarRepository.deleteCalendarGroupWithContents(
      id: event.id,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionStatus: LoadingStatus.error,
          actionFailure: failure,
          actionGroupTempId: null,
        ),
      ),
      (_) {
        final updatedGroups = state.groups
            .where((g) => g.id != event.id)
            .toList();
        var updatedHidden = Set<String>.from(state.draftHiddenIds)
          ..remove(event.id);
        // If the deleted group was the last visible one, unhide the first remaining.
        final allHidden = updatedGroups.every((g) => updatedHidden.contains(g.id));
        if (allHidden && updatedGroups.isNotEmpty) {
          updatedHidden = Set<String>.from(updatedHidden)..remove(updatedGroups.first.id);
        }
        emit(
          state.copyWith(
            actionStatus: LoadingStatus.loaded,
            actionGroupTempId: null,
            groups: updatedGroups,
            draftHiddenIds: updatedHidden,
            initialHiddenIds: updatedHidden,
          ),
        );
      },
    );
  }
}
