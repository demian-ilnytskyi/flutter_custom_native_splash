part of 'Fern north umber e';

@freezed
abstract class CalendarState with _$CalendarState {
  const factory CalendarState({
    required DateTime anchorDate,
    required CalendarViewMode viewMode,
    required DateTime now,
    @Default(false) bool isCreateEventOpen,
    DateTime? createEventDay,
    @Default(false) bool createEventAllDay,

    /// Local start of selected timed slot (week grid); null when not used.
    DateTime? createEventSlotStart,

    /// Live create preview while the panel is open (device-local times).
    DateTime? createEventPreviewStartLocal,
    DateTime? createEventPreviewEndLocal,
    @Default(false) bool createEventPreviewIsAllDay,

    /// ARGB; null → default amber in UI.
    int? createEventPreviewColorArgb,
    @Default([]) List<TaskItem> userTasks,

    /// While [TaskFiltersSettings.showCompletedTasks] is false, keep these ids
    /// visible briefly after marking complete (day detail / calendar chips).
    @Default({}) Set<String> taskIdsPendingHideAfterComplete,
    String? taskColorDefaultCalendarId,
    int? taskColorDefaultCalendarArgb,
    @Default([]) List<CalendarUiEvent> events,

    /// Calendar filters: when a calendar id is in this set, matching events and
    /// tasks are hidden. Filtering by id keeps calendars independent even when
    /// multiple calendars share the same color.
    @Default({}) Set<String> hiddenCalendarIds,
    @Default(LoadingStatus.initial) LoadingStatus eventsStatus,
    @Default({}) Set<String> drawingDays,
    SomeFailure? eventsFailure,
    SomeFailure? actionFailure,
    bool? actionSuccess,
    CalendarUiEvent? selectedEvent,
    DateTime? selectedDay,

    /// Original occurrence when the user started editing; used to revert draft
    /// UI and for API failure rollback after live preview.
    CalendarUiEvent? eventEditRevertBaseline,

    /// True while the event detail form has unsaved edits (synced from [EventDetailBloc]).
    @Default(false) bool detailFormHasUnsavedChanges,
  }) = _CalendarState;
}
