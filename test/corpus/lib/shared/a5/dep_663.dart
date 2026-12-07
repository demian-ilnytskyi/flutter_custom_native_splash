part of 'Fern north umber e';

@freezed
sealed class CalendarBlocEvent with _$CalendarBlocEvent {
  const factory CalendarBlocEvent.viewModeChanged(CalendarViewMode mode) =
      _CalendarViewModeChanged;
  const factory CalendarBlocEvent.previousRequested() =
      _CalendarPreviousRequested;
  const factory CalendarBlocEvent.nextRequested() = _CalendarNextRequested;

  /// Moves [CalendarState.anchorDate] to today (local) in the current view mode.
  const factory CalendarBlocEvent.jumpToTodayRequested() =
      _CalendarJumpToTodayRequested;
  const factory CalendarBlocEvent.nowTicked(DateTime now) = _CalendarNowTicked;
  const factory CalendarBlocEvent.createEventRequested() =
      _CalendarCreateEventRequested;
  const factory CalendarBlocEvent.createEventForDayRequested(DateTime day) =
      _CalendarCreateEventForDayRequested;

  /// Opens create panel for a timed slot (local date + hour).
  const factory CalendarBlocEvent.createEventForSlotRequested(
    DateTime startLocal,
  ) = _CalendarCreateEventForSlotRequested;
  const factory CalendarBlocEvent.createEventDismissed() =
      _CalendarCreateEventDismissed;
  const factory CalendarBlocEvent.createEventDismissedKeepPreview() =
      _CalendarCreateEventDismissedKeepPreview;

  /// Syncs week/month create preview with [CreateEventBloc] (time, all-day, color).
  const factory CalendarBlocEvent.createEventLivePreviewUpdated({
    required DateTime startLocal,
    required DateTime endLocal,
    required bool isAllDay,
    int? colorArgb,
  }) = _CalendarCreateEventLivePreviewUpdated;
  const factory CalendarBlocEvent.eventUpdateRequested(
    CalendarUiEvent updatedEvent, {
    RecurrenceUpdateScope? recurrenceScope,
    DateTime? occurrenceStartUtc,

    /// When set (e.g. week drag-drop), list is updated immediately; on failure
    /// we revert this occurrence; on success we skip a full events reload.
    CalendarUiEvent? previousOccurrenceForOptimisticUpdate,
  }) = _CalendarEventUpdateRequested;
  const factory CalendarBlocEvent.eventDeleteRequested(
    CalendarUiEvent event, {
    RecurrenceUpdateScope? recurrenceScope,
    DateTime? occurrenceStartUtc,
  }) = _CalendarEventDeleteRequested;
  const factory CalendarBlocEvent.eventsLoadRequested() =
      _CalendarEventsLoadRequested;
  const factory CalendarBlocEvent.daySelected(DateTime day) =
      _CalendarDaySelected;
  const factory CalendarBlocEvent.eventSelected(CalendarUiEvent event) =
      _CalendarUiEventSelected;
  const factory CalendarBlocEvent.selectionCleared() =
      _CalendarSelectionCleared;

  /// Live calendar preview while the event detail panel is edited.
  const factory CalendarBlocEvent.eventDetailDraftPreviewUpdated(
    CalendarUiEvent preview,
  ) = _CalendarEventDetailDraftPreviewUpdated;

  /// Restore list/selection from [eventEditRevertBaseline] after discard.
  const factory CalendarBlocEvent.eventDetailDraftReverted() =
      _CalendarEventDetailDraftReverted;

  /// Clear draft baseline after successful save or when closing without edits.
  const factory CalendarBlocEvent.eventDetailDraftSessionCleared() =
      _CalendarEventDetailDraftSessionCleared;

  /// Mirrors [EventDetailState.hasChanges] while the detail panel is open.
  const factory CalendarBlocEvent.detailFormUnsavedUpdated({
    required bool hasUnsaved,
  }) = _CalendarDetailFormUnsavedUpdated;

  const factory CalendarBlocEvent.actionMessageConsumed() =
      _CalendarActionMessageConsumed;

  const factory CalendarBlocEvent.drawingStatusUpdated(
    DateTime day, {
    required bool isEdited,
  }) = _CalendarDrawingStatusUpdated;

  /// Toggle task completion from day-detail sidebar (persists via [TasksRepository]).
  const factory CalendarBlocEvent.userTaskCompletionToggled(
    String taskId, {
    String? occurrenceDateIso,
  }) = _CalendarUserTaskCompletionToggled;

  /// Remove task id from [CalendarState.taskIdsPendingHideAfterComplete] after delay.
  const factory CalendarBlocEvent.userTaskCompletionHideGraceElapsed(
    String taskId,
  ) = _CalendarUserTaskCompletionHideGraceElapsed;

  /// Toggles visibility for a calendar/group id.
  const factory CalendarBlocEvent.calendarColorFilterToggled(
    String calendarId,
  ) = _CalendarColorFilterToggled;

  /// Clears all calendar color filters (shows all events).
  const factory CalendarBlocEvent.calendarColorFiltersCleared() =
      _CalendarColorFiltersCleared;

  /// Replaces [CalendarState.hiddenCalendarIds] (e.g. when confirming the
  /// calendar filter dialog).
  const factory CalendarBlocEvent.calendarColorFiltersApply(
    Set<String> hiddenCalendarIds,
  ) = _CalendarColorFiltersApply;

  const factory CalendarBlocEvent.selectEventById(
    String id, {
    DateTime? date,
  }) = _CalendarSelectEventById;

  /// Immediately removes all events and tasks for [calendarGroupId] from local state.
  const factory CalendarBlocEvent.calendarGroupDeleted(String calendarGroupId) =
      _CalendarCalendarGroupDeleted;
}
