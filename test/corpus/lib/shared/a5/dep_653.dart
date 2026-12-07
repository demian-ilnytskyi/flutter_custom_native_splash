import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'dep_638.dart';
import 'dep_654.dart';
import 'dep_655.dart';
import 'dep_656.dart';
import 'dep_657.dart';
import 'dep_658.dart';
import 'dep_659.dart';
import 'dep_660.dart';
import 'dep_661.dart';
import 'dep_662.dart'
    show taskCalendarIdIsUuid, taskStorageForUiCalendarId;
import 'package:timezone/timezone.dart' show Location, TZDateTime, local;

part 'calendar_bloc.freezed.dart';
part 'dep_663.dart';
part 'dep_664.dart';

const Duration _kCalendarHideCompletedTaskGrace = Duration(milliseconds: 2500);

enum CalendarViewMode { week, month, year }

/// Returns the UTC range that covers [viewMode] for [anchorDate] in [location].
///
/// All day boundaries are constructed as midnight in the user's settings
/// timezone so the query window aligns with the displayed calendar pages.
(DateTime startUtc, DateTime endUtc) calendarDateRangeUtcForView({
  required DateTime anchorDate,
  required CalendarViewMode viewMode,
  required Location location,
  required StartOfWeekEnum weekStartsOn,
}) {
  switch (viewMode) {
    case CalendarViewMode.week:
      final weekStart = weekContainingLocal(anchorDate, weekStartsOn);
      final intervalStart = TZDateTime(
        location,
        weekStart.year,
        weekStart.month,
        weekStart.day,
      );
      final intervalEnd = TZDateTime(
        location,
        weekStart.year,
        weekStart.month,
        weekStart.day + 7,
      );
      return (intervalStart.toUtc(), intervalEnd.toUtc());
    case CalendarViewMode.month:
      final (gridStart, gridEnd) = monthGridRange(anchorDate, weekStartsOn);
      final rangeStart = TZDateTime(
        location,
        gridStart.year,
        gridStart.month,
        gridStart.day,
      );
      final rangeEnd = TZDateTime(
        location,
        gridEnd.year,
        gridEnd.month,
        gridEnd.day,
      );
      return (rangeStart.toUtc(), rangeEnd.toUtc());
    case CalendarViewMode.year:
      final yearStart = TZDateTime(location, anchorDate.year);
      final yearEnd = TZDateTime(location, anchorDate.year + 1);
      return (yearStart.toUtc(), yearEnd.toUtc());
  }
}

CalendarState _initialCalendarState({
  required AppClockRepository appClockRepository,
  required CalendarSessionRepository calendarSessionRepository,
  required UserRepository userRepository,
  DateTime? initSelectEventDate,
  CalendarViewMode? initViewMode,
}) {
  final now = appClockRepository.currentLocal;
  final seed = calendarSessionRepository.seedNavigation(now);
  final idx = seed.viewModeIndex.clamp(0, CalendarViewMode.values.length - 1);
  final viewMode = initViewMode ?? CalendarViewMode.values[idx];
  final anchorDate = initSelectEventDate ?? seed.anchorDate;

  final user = userRepository.currentUser;
  if (user.isEmpty) {
    calendarSessionRepository.clearContent();
    return CalendarState(
      anchorDate: anchorDate,
      viewMode: viewMode,
      now: now,
      selectedDay: seed.selectedDay,
    );
  }

  final location = TimeZoneState.toLocation(
    userRepository.currentUserSetting.timezone,
  );
  final (startUtc, endUtc) = calendarDateRangeUtcForView(
    anchorDate: anchorDate,
    viewMode: viewMode,
    location: location,
    weekStartsOn: userRepository.currentUserSetting.startOfWeek,
  );
  final snap = calendarSessionRepository.contentIfMatching(
    userId: user.id,
    startUtc: startUtc,
    endUtc: endUtc,
  );

  final hiddenCalendarIds = calendarSessionRepository.hiddenCalendarIds;

  if (snap == null) {
    return CalendarState(
      anchorDate: anchorDate,
      viewMode: viewMode,
      now: now,
      selectedDay: seed.selectedDay,
      hiddenCalendarIds: hiddenCalendarIds,
    );
  }

  return CalendarState(
    anchorDate: anchorDate,
    viewMode: viewMode,
    now: now,
    selectedDay: seed.selectedDay,
    hiddenCalendarIds: hiddenCalendarIds,
    events: snap.events,
    userTasks: snap.userTasks,
    drawingDays: snap.drawingDays,
    taskColorDefaultCalendarId: snap.taskColorDefaultCalendarId,
    taskColorDefaultCalendarArgb: snap.taskColorDefaultCalendarArgb,
    eventsStatus: LoadingStatus.loaded,
  );
}

@injectable
class CalendarBloc extends SafeBloc<CalendarBlocEvent, CalendarState> {
  CalendarBloc({
    required CalendarRepository calendarRepository,
    required UserRepository userRepository,
    required IDashboardRepository dashboardRepository,
    required AppClockRepository appClockRepository,
    required TasksRepository tasksRepository,
    required TaskFiltersRepository taskFiltersRepository,
    required CalendarSessionRepository calendarSessionRepository,
    @factoryParam (String?, DateTime?, CalendarViewMode?)? initSelectEvent,
  }) : _calendarRepository = calendarRepository,
       _userRepository = userRepository,
       _dashboardRepository = dashboardRepository,
       _appClockRepository = appClockRepository,
       _tasksRepository = tasksRepository,
       _taskFiltersRepository = taskFiltersRepository,
       _calendarSessionRepository = calendarSessionRepository,
       _initSelectEventId = initSelectEvent?.$1,
       super(
         _initialCalendarState(
           appClockRepository: appClockRepository,
           calendarSessionRepository: calendarSessionRepository,
           userRepository: userRepository,
           initSelectEventDate: initSelectEvent?.$2,
           initViewMode: initSelectEvent?.$3,
         ),
       ) {
    on<_CalendarViewModeChanged>(_onViewModeChanged);
    on<_CalendarPreviousRequested>(_onPreviousRequested);
    on<_CalendarNextRequested>(_onNextRequested);
    on<_CalendarJumpToTodayRequested>(_onJumpToTodayRequested);
    on<_CalendarNowTicked>(_onNowTicked);
    on<_CalendarCreateEventRequested>(_onCreateEventRequested);
    on<_CalendarCreateEventForDayRequested>(_onCreateEventForDayRequested);
    on<_CalendarCreateEventForSlotRequested>(_onCreateEventForSlotRequested);
    on<_CalendarCreateEventDismissed>(_onCreateEventDismissed);
    on<_CalendarCreateEventDismissedKeepPreview>(
      _onCreateEventDismissedKeepPreview,
    );
    on<_CalendarCreateEventLivePreviewUpdated>(
      _onCreateEventLivePreviewUpdated,
    );
    on<_CalendarEventUpdateRequested>(_onEventUpdateRequested);
    on<_CalendarEventDeleteRequested>(_onEventDeleteRequested);
    on<_CalendarEventsLoadRequested>(_onEventsLoadRequested);
    on<_CalendarDaySelected>(_onDaySelected);
    on<_CalendarUiEventSelected>(_onEventSelected);
    on<_CalendarSelectionCleared>(_onSelectionCleared);
    on<_CalendarEventDetailDraftPreviewUpdated>(
      _onEventDetailDraftPreviewUpdated,
    );
    on<_CalendarEventDetailDraftReverted>(_onEventDetailDraftReverted);
    on<_CalendarEventDetailDraftSessionCleared>(
      _onEventDetailDraftSessionCleared,
    );
    on<_CalendarDetailFormUnsavedUpdated>(_onDetailFormUnsavedUpdated);
    on<_CalendarActionMessageConsumed>(_onActionMessageConsumed);
    on<_CalendarDrawingStatusUpdated>(_onDrawingStatusUpdated);
    on<_CalendarUserTaskCompletionToggled>(_onUserTaskCompletionToggled);
    on<_CalendarUserTaskCompletionHideGraceElapsed>(
      _onUserTaskCompletionHideGraceElapsed,
    );
    on<_CalendarColorFilterToggled>(_onCalendarColorFilterToggled);
    on<_CalendarColorFiltersCleared>(_onCalendarColorFiltersCleared);
    on<_CalendarColorFiltersApply>(_onCalendarColorFiltersApply);
    on<_CalendarSelectEventById>(_onSelectEventById);
    on<_CalendarCalendarGroupDeleted>(_onCalendarGroupDeleted);
    add(CalendarBlocEvent.nowTicked(_appClockRepository.currentLocal));
    _appClockSubscription = _appClockRepository.dayChanges.listen((now) {
      add(CalendarBlocEvent.nowTicked(now));
    });
    _holidaySettingsSignature = _buildHolidaySettingsSignature(
      _userRepository.currentUserSetting,
    );
    _userSettingSubscription = _userRepository.userSetting.listen((
      userSetting,
    ) {
      _latestStreamUserSetting = userSetting;
      final nextSignature = _buildHolidaySettingsSignature(userSetting);
      if (nextSignature == _holidaySettingsSignature) return;
      _holidaySettingsSignature = nextSignature;
      add(const CalendarBlocEvent.eventsLoadRequested());
    });
    _calendarGroupDeletedSubscription = _calendarRepository.calendarGroupDeleted
        .listen((id) {
          if (!isClosed) add(CalendarBlocEvent.calendarGroupDeleted(id));
        });
  }

  @override
  void onChange(Change<CalendarState> change) {
    super.onChange(change);
    final prev = change.currentState;
    final curr = change.nextState;
    if (prev.anchorDate != curr.anchorDate ||
        prev.viewMode != curr.viewMode ||
        prev.selectedDay != curr.selectedDay) {
      _calendarSessionRepository.captureNavigation(
        anchorDate: curr.anchorDate,
        viewModeIndex: curr.viewMode.index,
        selectedDay: curr.selectedDay,
      );
    }
    if (prev.hiddenCalendarIds != curr.hiddenCalendarIds) {
      _calendarSessionRepository.captureHiddenCalendarIds(
        curr.hiddenCalendarIds,
      );
    }
  }

  final CalendarRepository _calendarRepository;
  final UserRepository _userRepository;
  final IDashboardRepository _dashboardRepository;
  final AppClockRepository _appClockRepository;
  final TasksRepository _tasksRepository;
  final TaskFiltersRepository _taskFiltersRepository;
  final CalendarSessionRepository _calendarSessionRepository;
  StreamSubscription<DateTime>? _appClockSubscription;
  StreamSubscription<UserSetting>? _userSettingSubscription;
  StreamSubscription<String>? _calendarGroupDeletedSubscription;
  List<CalendarGroup> _calendarGroups = const <CalendarGroup>[];
  late String _holidaySettingsSignature;
  UserSetting? _latestStreamUserSetting;

  String? _initSelectEventId;

  void _onNowTicked(_CalendarNowTicked event, Emitter<CalendarState> emit) {
    final prev = state.now;
    final next = event.now;
    if (prev.year == next.year &&
        prev.month == next.month &&
        prev.day == next.day &&
        prev.hour == next.hour &&
        prev.minute == next.minute) {
      return;
    }

    final calendarDayChanged =
        prev.year != next.year ||
        prev.month != next.month ||
        prev.day != next.day;

    if (!calendarDayChanged) {
      emit(state.copyWith(now: next));
      return;
    }

    final today = DateTime(next.year, next.month, next.day);
    emit(
      state.copyWith(
        now: next,
        anchorDate: today,
        selectedDay: null,
        selectedEvent: null,
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
      ),
    );
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onViewModeChanged(
    _CalendarViewModeChanged event,
    Emitter<CalendarState> emit,
  ) {
    if (event.mode == state.viewMode) return;
    emit(state.copyWith(viewMode: event.mode));
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onPreviousRequested(
    _CalendarPreviousRequested event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(anchorDate: _shiftDate(-1)));
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onNextRequested(
    _CalendarNextRequested event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(anchorDate: _shiftDate(1)));
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onJumpToTodayRequested(
    _CalendarJumpToTodayRequested event,
    Emitter<CalendarState> emit,
  ) {
    final n = state.now;
    final today = DateTime(n.year, n.month, n.day);
    emit(state.copyWith(anchorDate: today));
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onCreateEventRequested(
    _CalendarCreateEventRequested event,
    Emitter<CalendarState> emit,
  ) {
    final now = state.now;
    final fallbackStart = DateTime(now.year, now.month, now.day, now.hour);
    final previewEnd = fallbackStart.add(const Duration(hours: 1));
    emit(
      state.copyWith(
        isCreateEventOpen: true,
        createEventDay: null,
        createEventAllDay: false,
        createEventSlotStart: null,
        selectedDay: null,
        selectedEvent: null,
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
        createEventPreviewStartLocal: fallbackStart,
        createEventPreviewEndLocal: previewEnd,
        createEventPreviewIsAllDay: false,
        createEventPreviewColorArgb: null,
      ),
    );
  }

  void _onCreateEventForDayRequested(
    _CalendarCreateEventForDayRequested event,
    Emitter<CalendarState> emit,
  ) {
    final d = DateTime(event.day.year, event.day.month, event.day.day);
    if (state.isCreateEventOpen &&
        state.createEventAllDay &&
        state.createEventDay != null &&
        state.createEventDay!.year == d.year &&
        state.createEventDay!.month == d.month &&
        state.createEventDay!.day == d.day) {
      return;
    }
    emit(
      state.copyWith(
        isCreateEventOpen: true,
        createEventDay: d,
        createEventAllDay: true,
        createEventSlotStart: null,
        selectedDay: null,
        selectedEvent: null,
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
        createEventPreviewStartLocal: d,
        createEventPreviewEndLocal: d,
        createEventPreviewIsAllDay: true,
        createEventPreviewColorArgb: state.isCreateEventOpen
            ? state.createEventPreviewColorArgb
            : null,
      ),
    );
  }

  void _onCreateEventForSlotRequested(
    _CalendarCreateEventForSlotRequested event,
    Emitter<CalendarState> emit,
  ) {
    final s = event.startLocal;
    final slot = DateTime(s.year, s.month, s.day, s.hour);
    if (state.isCreateEventOpen &&
        !state.createEventAllDay &&
        state.createEventSlotStart != null &&
        state.createEventSlotStart!.year == slot.year &&
        state.createEventSlotStart!.month == slot.month &&
        state.createEventSlotStart!.day == slot.day &&
        state.createEventSlotStart!.hour == slot.hour) {
      return;
    }
    final dayOnly = DateTime(slot.year, slot.month, slot.day);
    final previewEnd = slot.add(const Duration(hours: 1));
    emit(
      state.copyWith(
        isCreateEventOpen: true,
        createEventDay: dayOnly,
        createEventAllDay: false,
        createEventSlotStart: slot,
        selectedDay: null,
        selectedEvent: null,
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
        createEventPreviewStartLocal: slot,
        createEventPreviewEndLocal: previewEnd,
        createEventPreviewIsAllDay: false,
        createEventPreviewColorArgb: state.isCreateEventOpen
            ? state.createEventPreviewColorArgb
            : null,
      ),
    );
  }

  void _onCreateEventDismissed(
    _CalendarCreateEventDismissed event,
    Emitter<CalendarState> emit,
  ) {
    emit(
      state.copyWith(
        isCreateEventOpen: false,
        createEventDay: null,
        createEventAllDay: false,
        createEventSlotStart: null,
        createEventPreviewStartLocal: null,
        createEventPreviewEndLocal: null,
        createEventPreviewIsAllDay: false,
        createEventPreviewColorArgb: null,
      ),
    );
  }

  void _onCreateEventDismissedKeepPreview(
    _CalendarCreateEventDismissedKeepPreview event,
    Emitter<CalendarState> emit,
  ) {
    emit(
      state.copyWith(
        isCreateEventOpen: false,
        // Keep createEventDay/createEventAllDay to continue showing the
        // preview until events are reloaded and the real event appears.
        selectedDay: null,
        selectedEvent: null,
        eventEditRevertBaseline: null,
        createEventPreviewStartLocal: null,
        createEventPreviewEndLocal: null,
        createEventPreviewIsAllDay: false,
        // Keep chosen color while temporary preview is visible after submit.
        createEventPreviewColorArgb: state.createEventPreviewColorArgb,
      ),
    );
  }

  void _onCreateEventLivePreviewUpdated(
    _CalendarCreateEventLivePreviewUpdated event,
    Emitter<CalendarState> emit,
  ) {
    if (!state.isCreateEventOpen) return;
    emit(
      state.copyWith(
        createEventPreviewStartLocal: event.startLocal,
        createEventPreviewEndLocal: event.endLocal,
        createEventPreviewIsAllDay: event.isAllDay,
        createEventPreviewColorArgb: event.colorArgb,
        createEventSlotStart: event.isAllDay
            ? null
            : state.createEventSlotStart,
      ),
    );
  }

  void _onDaySelected(_CalendarDaySelected event, Emitter<CalendarState> emit) {
    var next = state;
    final b = next.eventEditRevertBaseline;
    final s = next.selectedEvent;
    if (b != null && s != null && s != b) {
      next = next.copyWith(events: _replaceOccurrence(next.events, s, b));
    }
    emit(
      next.copyWith(
        selectedDay: event.day,
        selectedEvent: null,
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
        isCreateEventOpen: false,
        createEventDay: null,
        createEventAllDay: false,
        createEventSlotStart: null,
        createEventPreviewStartLocal: null,
        createEventPreviewEndLocal: null,
        createEventPreviewIsAllDay: false,
        createEventPreviewColorArgb: null,
      ),
    );
  }

  void _onSelectEventById(
    _CalendarSelectEventById event,
    Emitter<CalendarState> emit,
  ) {
    final now = _appClockRepository.currentLocal;
    final target =
        state.events.firstWhereOrNull(
          (e) => e.id == event.id && e.startLocal.isSameDay(now),
        ) ??
        state.events.firstWhereOrNull((e) => e.id == event.id);

    if (target != null && !target.isHoliday) {
      add(CalendarBlocEvent.eventSelected(target));
      return;
    }

    final date = event.date;
    if (date == null) return;

    _initSelectEventId = event.id;
    emit(state.copyWith(anchorDate: DateTime(date.year, date.month, date.day)));
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onCalendarGroupDeleted(
    _CalendarCalendarGroupDeleted event,
    Emitter<CalendarState> emit,
  ) {
    final id = event.calendarGroupId;
    emit(
      state.copyWith(
        events: state.events.where((e) => e.calendarId != id).toList(),
        userTasks: state.userTasks.where((t) => t.calendarId != id).toList(),
        selectedEvent: state.selectedEvent?.calendarId == id
            ? null
            : state.selectedEvent,
      ),
    );
  }

  void _onEventSelected(
    _CalendarUiEventSelected event,
    Emitter<CalendarState> emit,
  ) {
    final tapped = event.event;
    if (tapped.isHoliday) return;
    var next = state;
    final b = next.eventEditRevertBaseline;
    final s = next.selectedEvent;
    // Live draft merged into [events]: revert before selecting another chip so the
    // grid does not keep unsaved data (and detail/form state stay consistent).
    if (b != null && s != null && s != b) {
      if (calendarUiKey(tapped) != calendarUiKey(s)) {
        next = next.copyWith(events: _replaceOccurrence(next.events, s, b));
      }
    }
    emit(
      next.copyWith(
        selectedEvent: tapped,
        eventEditRevertBaseline: tapped,
        selectedDay: null,
        detailFormHasUnsavedChanges: false,
        isCreateEventOpen: false,
        createEventDay: null,
        createEventAllDay: false,
        createEventSlotStart: null,
        createEventPreviewStartLocal: null,
        createEventPreviewEndLocal: null,
        createEventPreviewIsAllDay: false,
        createEventPreviewColorArgb: null,
      ),
    );
  }

  void _onSelectionCleared(
    _CalendarSelectionCleared event,
    Emitter<CalendarState> emit,
  ) {
    final baseline = state.eventEditRevertBaseline;
    final sel = state.selectedEvent;
    // Closing the event editor: if a live draft was merged into [events],
    // restore the occurrence from [eventEditRevertBaseline] so the grid does
    // not keep unsaved preview data (or lose the chip until the next reload).
    if (baseline != null && sel != null) {
      emit(
        state.copyWith(
          events: _replaceOccurrence(state.events, sel, baseline),
          selectedEvent: null,
          selectedDay: null,
          eventEditRevertBaseline: null,
          detailFormHasUnsavedChanges: false,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        selectedEvent: null,
        selectedDay: null,
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
      ),
    );
  }

  void _onEventDetailDraftPreviewUpdated(
    _CalendarEventDetailDraftPreviewUpdated event,
    Emitter<CalendarState> emit,
  ) {
    final preview = event.preview;
    final from = state.selectedEvent;
    if (from == null || from.id != preview.id) return;

    final baseline = state.eventEditRevertBaseline ?? from;
    emit(
      state.copyWith(
        events: _replaceOccurrence(state.events, from, preview),
        selectedEvent: preview,
        eventEditRevertBaseline: baseline,
      ),
    );
  }

  void _onEventDetailDraftReverted(
    _CalendarEventDetailDraftReverted event,
    Emitter<CalendarState> emit,
  ) {
    final baseline = state.eventEditRevertBaseline;
    final sel = state.selectedEvent;
    if (baseline == null || sel == null) {
      emit(state.copyWith(eventEditRevertBaseline: null));
      return;
    }
    emit(
      state.copyWith(
        events: _replaceOccurrence(state.events, sel, baseline),
        selectedEvent: baseline,
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
      ),
    );
  }

  void _onEventDetailDraftSessionCleared(
    _CalendarEventDetailDraftSessionCleared event,
    Emitter<CalendarState> emit,
  ) {
    emit(
      state.copyWith(
        eventEditRevertBaseline: null,
        detailFormHasUnsavedChanges: false,
      ),
    );
  }

  void _onDetailFormUnsavedUpdated(
    _CalendarDetailFormUnsavedUpdated event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(detailFormHasUnsavedChanges: event.hasUnsaved));
  }

  void _onActionMessageConsumed(
    _CalendarActionMessageConsumed event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(actionFailure: null, actionSuccess: null));
  }

  Future<void> _onEventUpdateRequested(
    _CalendarEventUpdateRequested event,
    Emitter<CalendarState> emit,
  ) async {
    final user = _userRepository.currentUser;
    if (user.isEmpty) return;

    final optimisticFrom = event.previousOccurrenceForOptimisticUpdate;
    if (event.updatedEvent.isHoliday || (optimisticFrom?.isHoliday ?? false)) {
      return;
    }

    final e = event.updatedEvent;
    // IMPORTANT: we need the pre-edit baseline to know whether a recurrence row
    // exists server-side. For a non-recurring event, turning on recurrence
    // should call createEventRecurrence (not updateEventRecurrence).
    final baselineBeforeSave =
        state.eventEditRevertBaseline ?? state.selectedEvent ?? optimisticFrom;
    final wasRecurringBeforeSave = baselineBeforeSave?.isRecurring ?? false;

    var nextState = state.copyWith(actionFailure: null, actionSuccess: null);
    if (optimisticFrom != null) {
      final hasFrom = nextState.events.any(
        (ev) => calendarUiKey(ev) == calendarUiKey(optimisticFrom),
      );
      if (hasFrom) {
        nextState = nextState.copyWith(
          events: _replaceOccurrence(nextState.events, optimisticFrom, e),
          selectedEvent: _selectedEventAfterOccurrenceReplace(
            nextState.selectedEvent,
            optimisticFrom,
            e,
          ),
          eventEditRevertBaseline: _baselineAfterOccurrenceReplace(
            baseline: nextState.eventEditRevertBaseline,
            from: optimisticFrom,
            to: e,
          ),
        );
      } else {
        final sel = nextState.selectedEvent;
        if (sel != null) {
          nextState = nextState.copyWith(
            events: _replaceOccurrence(nextState.events, sel, e),
            selectedEvent: _selectedEventAfterOccurrenceReplace(
              nextState.selectedEvent,
              sel,
              e,
            ),
            eventEditRevertBaseline: _baselineAfterOccurrenceReplace(
              baseline: nextState.eventEditRevertBaseline,
              from: sel,
              to: e,
            ),
          );
        }
      }
    }
    emit(nextState);

    final colorHex = colorToHex(e.color);

    if (event.recurrenceScope == RecurrenceUpdateScope.thisOnly &&
        event.occurrenceStartUtc != null) {
      // Create new single event with modified data + cancel this occurrence
      final createResult = await _calendarRepository.createEventForUser(
        ownerId: user.id,
        title: e.title,
        description: e.description,
        location: e.location,
        coordinate: e.coordinate,
        startUtc: e.startUtc,
        endUtc: e.endUtc,
        allDay: e.isAllDay,
        colorHex: colorHex,
        calendarId: e.calendarId,
      );
      CalendarEvent? createdEvent;
      final exceptionResult = await createResult.fold(
        (f) => Future.value(Left<SomeFailure, void>(f)),
        (created) {
          createdEvent = created;
          return _calendarRepository.createEventException(
            eventId: e.id,
            originalStartTime: event.occurrenceStartUtc!,
            cancelled: true,
          );
        },
      );
      exceptionResult.fold(
        (failure) => emit(state.copyWith(actionFailure: failure)),
        (_) {
          if (createdEvent != null) {
            final newUiEvent = calendarEventToUi(
              createdEvent!,
              calendarGroups: _calendarGroups,
            );
            emit(
              state.copyWith(
                actionSuccess: true,
                selectedEvent: newUiEvent,
                eventEditRevertBaseline: newUiEvent,
                detailFormHasUnsavedChanges: false,
              ),
            );
          }
          add(const CalendarBlocEvent.eventsLoadRequested());
        },
      );
      return;
    }

    final result = await _calendarRepository.updateEvent(
      CalendarEventUpdateInput(
        eventId: e.id,
        title: e.title,
        calendarId: e.calendarId,
        description: e.description,
        location: e.location,
        coordinate: e.coordinate,
        startUtc: e.startUtc,
        endUtc: e.endUtc,
        durationMinutes: e.endUtc.difference(e.startUtc).inMinutes,
        allDay: e.isAllDay,
        colorHex: colorHex,
      ),
    );

    if (result.isLeft()) {
      result.fold((failure) {
        if (optimisticFrom != null) {
          emit(
            state.copyWith(
              events: _replaceOccurrence(state.events, e, optimisticFrom),
              selectedEvent: _selectedEventAfterOccurrenceReplace(
                state.selectedEvent,
                e,
                optimisticFrom,
              ),
              eventEditRevertBaseline: _baselineAfterOccurrenceReplace(
                baseline: state.eventEditRevertBaseline,
                from: e,
                to: optimisticFrom,
              ),
              actionFailure: failure,
            ),
          );
        } else {
          emit(state.copyWith(actionFailure: failure));
        }
      }, (_) {});
      return;
    }

    // When updating recurring event with "apply to all", also update
    // recurrence rule (e.g. end date) so occurrences beyond new end are removed.
    if (e.isRecurring &&
        e.recurrenceFrequency != null &&
        e.recurrenceFrequency!.isNotEmpty) {
      final calendarLocation = TimeZoneState.toLocation(
        _userRepository.currentUserSetting.timezone,
      );
      final templateUtc = e.templateStartUtc ?? e.startUtc;
      final utc = templateUtc.toUtc();
      final DateTime recurrenceWallClock;
      if (e.isAllDay) {
        recurrenceWallClock = DateTime(utc.year, utc.month, utc.day);
      } else {
        final wall = TZDateTime.from(utc, calendarLocation);
        recurrenceWallClock = DateTime(
          wall.year,
          wall.month,
          wall.day,
          wall.hour,
          wall.minute,
          wall.second,
          wall.millisecond,
          wall.microsecond,
        );
      }
      final recurrenceAnchorUtc = recurrenceRuleAnchorUtc(
        startWallClock: recurrenceWallClock,
        isAllDay: e.isAllDay,
        calendarLocation: calendarLocation,
      );
      final rrule = buildRruleString(
        frequency: e.recurrenceFrequency!,
        startUtc: recurrenceAnchorUtc,
        daysOfWeek: e.recurrenceDaysOfWeek,
        endDate: e.recurrenceEndDate,
      );
      final recResult = await (wasRecurringBeforeSave
          ? _calendarRepository.updateEventRecurrence(
              eventId: e.id,
              rrule: rrule,
            )
          : _calendarRepository.createEventRecurrence(
              eventId: e.id,
              rrule: rrule,
            ));
      recResult.fold(
        (recFailure) {
          emit(state.copyWith(actionFailure: recFailure));
        },
        (_) {
          final updatedSelectedEvent = state.selectedEvent?.id == e.id
              ? e
              : state.selectedEvent;
          emit(
            state.copyWith(
              actionSuccess: true,
              selectedEvent: updatedSelectedEvent,
            ),
          );
        },
      );
      add(const CalendarBlocEvent.eventsLoadRequested());
    } else {
      final updatedSelectedEvent = state.selectedEvent?.id == e.id
          ? e
          : state.selectedEvent;
      emit(
        state.copyWith(
          actionSuccess: true,
          selectedEvent: updatedSelectedEvent,
        ),
      );
      if (optimisticFrom == null) {
        add(const CalendarBlocEvent.eventsLoadRequested());
      }
    }
  }

  Future<void> _onEventDeleteRequested(
    _CalendarEventDeleteRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(state.copyWith(actionFailure: null, actionSuccess: null));

    if (state.selectedEvent?.id == event.event.id) {
      emit(
        state.copyWith(
          selectedEvent: null,
          selectedDay: null,
          eventEditRevertBaseline: null,
          isCreateEventOpen: false,
          createEventDay: null,
          createEventAllDay: false,
          createEventSlotStart: null,
          createEventPreviewStartLocal: null,
          createEventPreviewEndLocal: null,
          createEventPreviewIsAllDay: false,
          createEventPreviewColorArgb: null,
          detailFormHasUnsavedChanges: false,
        ),
      );
    }
    if (event.recurrenceScope == RecurrenceUpdateScope.thisOnly &&
        event.occurrenceStartUtc != null) {
      final result = await _calendarRepository.createEventException(
        eventId: event.event.id,
        originalStartTime: event.occurrenceStartUtc!,
        cancelled: true,
      );
      result.fold((failure) => emit(state.copyWith(actionFailure: failure)), (
        _,
      ) {
        emit(state.copyWith(actionSuccess: true));
        add(const CalendarBlocEvent.eventsLoadRequested());
      });
      return;
    }
    final result = await _calendarRepository.deleteEvent(
      eventId: event.event.id,
    );
    result.fold((failure) => emit(state.copyWith(actionFailure: failure)), (_) {
      emit(state.copyWith(actionSuccess: true));
      add(const CalendarBlocEvent.eventsLoadRequested());
    });
  }

  Future<void> _onEventsLoadRequested(
    _CalendarEventsLoadRequested event,
    Emitter<CalendarState> emit,
  ) async {
    final user = _userRepository.currentUser;

    if (user.isEmpty) {
      _calendarSessionRepository.clearContent();
      _calendarGroups = const <CalendarGroup>[];
      _initSelectEventId = null;
      emit(
        CalendarState(
          anchorDate: state.anchorDate,
          viewMode: state.viewMode,
          now: state.now,
        ),
      );
      return;
    }

    final (startUtc, endUtc) = _dateRangeForView(
      state.anchorDate,
      state.viewMode,
    );

    emit(
      state.copyWith(
        eventsStatus:
            state.events.isNotEmpty ||
                state.userTasks.isNotEmpty ||
                state.drawingDays.isNotEmpty
            ? LoadingStatus.loaded
            : LoadingStatus.loading,
        eventsFailure: null,
      ),
    );

    // Load drawings status for the current view
    final drawingResultFuture = _dashboardRepository.getDashboardData(
      startDate: startUtc.toLocal(),
      endDate: endUtc.toLocal(),
      includeItems: false,
    );

    final setting =
        _latestStreamUserSetting ?? _userRepository.currentUserSetting;
    final result = await _calendarRepository.listEventsForUser(
      startUtc: startUtc,
      endUtc: endUtc,
      hiddenCalendarIds: state.hiddenCalendarIds,
      includeHolidays: setting.enabledHolidayTypes.isNotEmpty,
      langCode: setting.language.toLanguageTag(),
      setting: setting,
    );

    final drawingResult = await drawingResultFuture;

    final filters = _taskFiltersRepository.load();
    final groupsResult = await _calendarRepository.listCalendarGroups();
    groupsResult.fold((_) {}, (groups) => _calendarGroups = groups);
    final tasksResult = await _tasksRepository.listTasks(
      includeCompleted: filters.showCompletedTasks,
      priorityFilter: filters.priorityFilter,
    );
    final defaultCalResult = await _calendarRepository
        .getOrCreateDefaultCalendar(user.id);

    String? taskDefId;
    int? taskDefArgb;
    defaultCalResult.fold((_) {}, (cal) {
      taskDefId = cal.id;
      taskDefArgb = cal.color.toARGB32();
    });

    final patchedUserTasks = tasksResult.fold((_) => <TaskItem>[], (list) {
      final colored = _patchCalendarTaskColors(
        list,
        defaultCalendarId: taskDefId,
        defaultCalendarArgb: taskDefArgb,
      );
      final mergedWithPending = _mergePendingCompletedTasks(
        serverTasks: colored,
        priorityFilter: filters.priorityFilter,
      );
      return applyTaskFilters(
        tasks: mergedWithPending,
        showCompletedTasks: filters.showCompletedTasks,
        priorityFilter: filters.priorityFilter,
        taskIdsPendingHideAfterComplete: state.taskIdsPendingHideAfterComplete,
      );
    });

    await result.fold<Future<void>>(
      (failure) async {
        emit(
          state.copyWith(
            eventsStatus: LoadingStatus.error,
            eventsFailure: failure,
            userTasks: patchedUserTasks,
            taskColorDefaultCalendarId: taskDefId,
            taskColorDefaultCalendarArgb: taskDefArgb,
          ),
        );
      },
      (events) async {
        final location = TimeZoneState.toLocation(
          _userRepository.currentUserSetting.timezone,
        );
        final freshEvents = await expandRecurringEvents(
          events,
          startUtc,
          endUtc,
          calendarGroups: _calendarGroups,
          location: location,
        );

        final mergedEvents = _mergeEvents(
          oldEvents: state.events,
          newEvents: freshEvents,
          start: startUtc,
          end: endUtc,
        );

        // If we are showing the "create preview" chip, keep it visible until
        // the real created event appears in the loaded list.
        var nextCreateEventDay = state.createEventDay;
        var nextCreateEventAllDay = state.createEventAllDay;
        var nextCreateEventSlotStart = state.createEventSlotStart;
        if (nextCreateEventDay != null) {
          final dayStart = DateTime(
            nextCreateEventDay.year,
            nextCreateEventDay.month,
            nextCreateEventDay.day,
          );
          final dayEnd = dayStart.add(const Duration(days: 1));
          final hasCreatedEventOnDay = mergedEvents.any(
            (e) =>
                e.endLocal.isAfter(dayStart) && e.startLocal.isBefore(dayEnd),
          );
          if (hasCreatedEventOnDay) {
            nextCreateEventDay = null;
            nextCreateEventAllDay = false;
            nextCreateEventSlotStart = null;
          }
        } else if (nextCreateEventSlotStart != null && !nextCreateEventAllDay) {
          final slot = nextCreateEventSlotStart;
          final slotEnd = slot.add(const Duration(hours: 1));
          final hasTimedEvent = mergedEvents.any(
            (e) =>
                !e.isAllDay &&
                e.endLocal.isAfter(slot) &&
                e.startLocal.isBefore(slotEnd),
          );
          if (hasTimedEvent) {
            nextCreateEventDay = null;
            nextCreateEventSlotStart = null;
          }
        }

        final drawingDays = <String>{};
        drawingResult.fold(
          (_) {},
          (data) {
            for (final sheet in data.sheets) {
              if (sheet.isEdited && sheet.calendarDay != null) {
                drawingDays.add(sheet.calendarDay!.dateOnlyString);
              }
            }
          },
        );

        // Merge with existing drawing days to ensure pre-loaded data is preserved
        final mergedDrawingDays = Set<String>.from(state.drawingDays)
          ..addAll(drawingDays);

        emit(
          state.copyWith(
            eventsStatus: LoadingStatus.loaded,
            events: mergedEvents,
            drawingDays: mergedDrawingDays,
            userTasks: patchedUserTasks,
            taskColorDefaultCalendarId: taskDefId,
            taskColorDefaultCalendarArgb: taskDefArgb,
            createEventDay: nextCreateEventDay,
            createEventAllDay: nextCreateEventAllDay,
            createEventSlotStart: nextCreateEventSlotStart,
            createEventPreviewStartLocal: state.isCreateEventOpen
                ? state.createEventPreviewStartLocal
                : null,
            createEventPreviewEndLocal: state.isCreateEventOpen
                ? state.createEventPreviewEndLocal
                : null,
            createEventPreviewIsAllDay:
                state.isCreateEventOpen && state.createEventPreviewIsAllDay,
            createEventPreviewColorArgb:
                state.isCreateEventOpen ||
                    nextCreateEventDay != null ||
                    nextCreateEventSlotStart != null
                ? state.createEventPreviewColorArgb
                : null,
            eventsFailure: null,
          ),
        );

        _calendarSessionRepository.saveContent(
          userId: user.id,
          startUtc: startUtc,
          endUtc: endUtc,
          events: mergedEvents,
          userTasks: patchedUserTasks,
          drawingDays: mergedDrawingDays,
          taskColorDefaultCalendarId: taskDefId,
          taskColorDefaultCalendarArgb: taskDefArgb,
        );

        final now = _appClockRepository.currentLocal;
        final target =
            mergedEvents.firstWhereOrNull(
              (e) => e.id == _initSelectEventId && e.startLocal.isSameDay(now),
            ) ??
            mergedEvents.firstWhereOrNull((e) => e.id == _initSelectEventId);

        if (target != null) {
          final date = DateTime(
            target.startLocal.year,
            target.startLocal.month,
            target.startLocal.day,
          );
          emit(state.copyWith(anchorDate: date));

          Future.delayed(const Duration(seconds: 1), () {
            add(CalendarBlocEvent.eventSelected(target));
          });
        }

        _initSelectEventId = null;
      },
    );
  }

  Future<void> _onUserTaskCompletionToggled(
    _CalendarUserTaskCompletionToggled event,
    Emitter<CalendarState> emit,
  ) async {
    final id = event.taskId;
    final user = _userRepository.currentUser;
    if (user.isEmpty) return;

    final TaskItem current;
    try {
      current = state.userTasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return;
    }

    final toggled = current.copyWith(
      completed: !current.completed,
      completedAt: !current.completed ? DateTime.now() : null,
      updatedAt: DateTime.now(),
    );
    final (calUuid, secKey) = taskStorageForUiCalendarId(
      toggled.calendarId,
      state.taskColorDefaultCalendarId,
    );
    final needsDefaultCalendar =
        !taskCalendarIdIsUuid(toggled.calendarId) &&
        toggled.calendarId != TaskSectionIds.unassigned;
    if (needsDefaultCalendar && calUuid == null) return;

    final previousUserTasks = List<TaskItem>.from(state.userTasks);
    final previousPending = Set<String>.from(
      state.taskIdsPendingHideAfterComplete,
    );

    if (current.hasRepeat) {
      final occurrenceDateIso =
          event.occurrenceDateIso ??
          taskLocalDateToIso(state.selectedDay ?? state.now);
      if (occurrenceDateIso == null || occurrenceDateIso.isEmpty) return;

      final currentlyCompleted = current.occurrenceStates.any(
        (state) =>
            state.occurrenceDateIso == occurrenceDateIso && state.completed,
      );
      final nextCompleted = !currentlyCompleted;
      final optimisticOccurrence = TaskOccurrenceState(
        taskId: id,
        occurrenceDateIso: occurrenceDateIso,
        completed: nextCompleted,
        completedAt: nextCompleted ? DateTime.now() : null,
      );
      final optimisticTasks = state.userTasks.map((task) {
        if (task.id != id) return task;
        final nextStates = task.occurrenceStates
            .where((s) => s.occurrenceDateIso != occurrenceDateIso)
            .toList();
        if (nextCompleted) {
          nextStates.add(optimisticOccurrence);
        }
        return task.copyWith(occurrenceStates: nextStates);
      }).toList();
      final pending = Set<String>.from(state.taskIdsPendingHideAfterComplete);
      if (nextCompleted) {
        pending.add(id);
      } else {
        pending.remove(id);
      }
      emit(
        state.copyWith(
          userTasks: optimisticTasks,
          taskIdsPendingHideAfterComplete: pending,
        ),
      );

      final updateResult = await _tasksRepository
          .setRecurringTaskOccurrenceCompletion(
            id,
            occurrenceDateIso: occurrenceDateIso,
            completed: nextCompleted,
          );
      if (isClosed || emit.isDone) return;
      updateResult.fold(
        (_) {
          emit(
            state.copyWith(
              userTasks: previousUserTasks,
              taskIdsPendingHideAfterComplete: previousPending,
            ),
          );
        },
        (savedOccurrence) {
          final next = state.userTasks.map((task) {
            if (task.id != id) return task;
            final nextStates = task.occurrenceStates
                .where(
                  (s) =>
                      s.occurrenceDateIso != savedOccurrence.occurrenceDateIso,
                )
                .toList();
            if (savedOccurrence.completed) {
              nextStates.add(savedOccurrence);
            }
            return task.copyWith(occurrenceStates: nextStates);
          }).toList();
          emit(state.copyWith(userTasks: next));
          add(const CalendarBlocEvent.eventsLoadRequested());
        },
      );
      return;
    }

    final patchedOptimistic = toggled.copyWith(
      colorArgb: taskCalendarArgbResolved(
        toggled.calendarId,
        userDefaultCalendarId: state.taskColorDefaultCalendarId,
        userDefaultCalendarArgb: state.taskColorDefaultCalendarArgb,
      ),
    );
    final optimisticTasks = state.userTasks
        .map((t) => t.id == id ? patchedOptimistic : t)
        .toList();
    final filters = _taskFiltersRepository.load();
    final pending = Set<String>.from(state.taskIdsPendingHideAfterComplete);
    if (patchedOptimistic.completed) {
      pending.add(patchedOptimistic.id);
      unawaited(
        Future<void>.delayed(_kCalendarHideCompletedTaskGrace, () {
          if (isClosed) return;
          add(
            CalendarBlocEvent.userTaskCompletionHideGraceElapsed(
              patchedOptimistic.id,
            ),
          );
        }),
      );
    } else {
      pending.remove(patchedOptimistic.id);
    }
    emit(
      state.copyWith(
        userTasks: applyTaskFilters(
          tasks: optimisticTasks,
          showCompletedTasks: filters.showCompletedTasks,
          priorityFilter: filters.priorityFilter,
          taskIdsPendingHideAfterComplete: pending,
        ),
        taskIdsPendingHideAfterComplete: pending,
      ),
    );

    final updateResult = await _tasksRepository.updateTask(
      patchedOptimistic,
      storageCalendarUuid: calUuid,
      sectionKey: secKey,
    );
    if (isClosed || emit.isDone) return;
    updateResult.fold(
      (_) {
        emit(
          state.copyWith(
            userTasks: previousUserTasks,
            taskIdsPendingHideAfterComplete: previousPending,
          ),
        );
      },
      (saved) {
        final patched = saved.copyWith(
          colorArgb: taskCalendarArgbResolved(
            saved.calendarId,
            userDefaultCalendarId: state.taskColorDefaultCalendarId,
            userDefaultCalendarArgb: state.taskColorDefaultCalendarArgb,
          ),
        );
        final next = state.userTasks
            .map((t) => t.id == id ? patched : t)
            .toList();
        final filtersAfter = _taskFiltersRepository.load();
        final pendingAfter = Set<String>.from(
          state.taskIdsPendingHideAfterComplete,
        );
        if (patched.completed) {
          pendingAfter.add(patched.id);
        } else {
          pendingAfter.remove(patched.id);
        }
        emit(
          state.copyWith(
            userTasks: applyTaskFilters(
              tasks: next,
              showCompletedTasks: filtersAfter.showCompletedTasks,
              priorityFilter: filtersAfter.priorityFilter,
              taskIdsPendingHideAfterComplete: pendingAfter,
            ),
            taskIdsPendingHideAfterComplete: pendingAfter,
          ),
        );
        add(const CalendarBlocEvent.eventsLoadRequested());
      },
    );
  }

  void _onUserTaskCompletionHideGraceElapsed(
    _CalendarUserTaskCompletionHideGraceElapsed event,
    Emitter<CalendarState> emit,
  ) {
    final id = event.taskId;
    if (!state.taskIdsPendingHideAfterComplete.contains(id)) return;
    final pending = Set<String>.from(state.taskIdsPendingHideAfterComplete)
      ..remove(id);
    final filters = _taskFiltersRepository.load();
    emit(
      state.copyWith(
        userTasks: applyTaskFilters(
          tasks: state.userTasks,
          showCompletedTasks: filters.showCompletedTasks,
          priorityFilter: filters.priorityFilter,
          taskIdsPendingHideAfterComplete: pending,
        ),
        taskIdsPendingHideAfterComplete: pending,
      ),
    );
  }

  void _onCalendarColorFilterToggled(
    _CalendarColorFilterToggled event,
    Emitter<CalendarState> emit,
  ) {
    final next = Set<String>.from(state.hiddenCalendarIds);
    if (next.contains(event.calendarId)) {
      next.remove(event.calendarId);
    } else {
      final visibleCount = _calendarGroups.length - next.length;
      if (visibleCount <= 1) return;
      next.add(event.calendarId);
    }
    emit(state.copyWith(hiddenCalendarIds: next));
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onCalendarColorFiltersCleared(
    _CalendarColorFiltersCleared event,
    Emitter<CalendarState> emit,
  ) {
    if (state.hiddenCalendarIds.isEmpty) return;
    emit(state.copyWith(hiddenCalendarIds: const {}));
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onCalendarColorFiltersApply(
    _CalendarColorFiltersApply event,
    Emitter<CalendarState> emit,
  ) {
    emit(
      state.copyWith(
        hiddenCalendarIds: Set<String>.from(event.hiddenCalendarIds),
      ),
    );
    add(const CalendarBlocEvent.eventsLoadRequested());
  }

  void _onDrawingStatusUpdated(
    _CalendarDrawingStatusUpdated event,
    Emitter<CalendarState> emit,
  ) {
    final dateKey = event.day.dateOnlyString;
    final alreadyMarked = state.drawingDays.contains(dateKey);
    if (event.isEdited) {
      if (alreadyMarked) return;
      emit(state.copyWith(drawingDays: {...state.drawingDays, dateKey}));
      return;
    }
    if (!alreadyMarked) return;
    final updatedDays = Set<String>.from(state.drawingDays)..remove(dateKey);
    emit(state.copyWith(drawingDays: updatedDays));
  }

  List<TaskItem> _patchCalendarTaskColors(
    List<TaskItem> tasks, {
    required String? defaultCalendarId,
    required int? defaultCalendarArgb,
  }) {
    return tasks
        .map(
          (t) => t.copyWith(
            colorArgb: taskCalendarArgbResolved(
              t.calendarId,
              userDefaultCalendarId: defaultCalendarId,
              userDefaultCalendarArgb: defaultCalendarArgb,
              calendarGroups: _calendarGroups,
            ),
          ),
        )
        .toList();
  }

  List<TaskItem> _mergePendingCompletedTasks({
    required List<TaskItem> serverTasks,
    required Set<TaskPriority> priorityFilter,
  }) {
    final pendingIds = state.taskIdsPendingHideAfterComplete;
    if (pendingIds.isEmpty || state.userTasks.isEmpty) {
      return serverTasks;
    }

    final serverIds = serverTasks.map((t) => t.id).toSet();
    final pendingFromState = state.userTasks.where((t) {
      if (!pendingIds.contains(t.id)) return false;
      if (!t.completed) return false;
      if (serverIds.contains(t.id)) return false;
      if (priorityFilter.isNotEmpty &&
          (t.priority == null || !priorityFilter.contains(t.priority))) {
        return false;
      }
      return true;
    });

    if (pendingFromState.isEmpty) {
      return serverTasks;
    }

    return [...serverTasks, ...pendingFromState];
  }

  List<CalendarUiEvent> _mergeEvents({
    required List<CalendarUiEvent> oldEvents,
    required List<CalendarUiEvent> newEvents,
    required DateTime start,
    required DateTime end,
  }) {
    bool overlaps(CalendarUiEvent e) =>
        e.endUtc.isAfter(start) && e.startUtc.isBefore(end);

    final oldOverlappingLookup = <String, CalendarUiEvent>{
      for (final e in oldEvents.where(overlaps)) _calendarOccurrenceKey(e): e,
    };

    final patchedNew = newEvents
        .map(
          (ne) => _preferPreviousColorWhenServerFallbackAmber(
            ne,
            oldOverlappingLookup[_calendarOccurrenceKey(ne)],
          ),
        )
        .toList(growable: false);

    final result = [...oldEvents.where((e) => !overlaps(e)), ...patchedNew]
      ..sort(_eventComparator);

    return _deduplicateEvents(result);
  }

  String _calendarOccurrenceKey(CalendarUiEvent e) =>
      '${e.id}_${e.startUtc.millisecondsSinceEpoch}';

  /// Keeps picker / optimistic color when the refreshed server row still maps
  /// to the default amber fallback (`event.color` missing on RPC row).
  CalendarUiEvent _preferPreviousColorWhenServerFallbackAmber(
    CalendarUiEvent fromServer,
    CalendarUiEvent? previousOverlapping,
  ) {
    if (previousOverlapping == null) return fromServer;

    final serverSide = fromServer.color ?? amber;
    final prevSide = previousOverlapping.color ?? amber;
    final serverLooksLikeWarmFallback =
        serverSide.toARGB32() == amber.toARGB32();
    final prevWasDifferentAccent = prevSide.toARGB32() != amber.toARGB32();
    if (serverLooksLikeWarmFallback && prevWasDifferentAccent) {
      return CalendarUiEvent(
        id: fromServer.id,
        calendarId: fromServer.calendarId,
        title: fromServer.title,
        description: fromServer.description,
        location: fromServer.location,
        coordinate: fromServer.coordinate,
        startUtc: fromServer.startUtc,
        endUtc: fromServer.endUtc,
        isAllDay: fromServer.isAllDay,
        isHoliday: fromServer.isHoliday,
        color: previousOverlapping.color,
        recurrenceFrequency: fromServer.recurrenceFrequency,
        recurrenceDaysOfWeek: fromServer.recurrenceDaysOfWeek,
        recurrenceEndDate: fromServer.recurrenceEndDate,
        templateStartUtc: fromServer.templateStartUtc,
        templateEndUtc: fromServer.templateEndUtc,
      );
    }

    return fromServer;
  }

  /// Removes duplicate occurrences (same id + startUtc) to prevent flickering.
  List<CalendarUiEvent> _deduplicateEvents(List<CalendarUiEvent> events) {
    final seen = <String>{};
    return events
        .where((e) {
          final key = _calendarOccurrenceKey(e);
          return seen.add(key);
        })
        .toList(growable: false);
  }

  int _eventComparator(CalendarUiEvent a, CalendarUiEvent b) {
    final c = a.startUtc.compareTo(b.startUtc);
    if (c != 0) return c;

    final d = a.endUtc.compareTo(b.endUtc);
    if (d != 0) return d;

    final t = a.title.compareTo(b.title);
    if (t != 0) return t;

    return a.id.compareTo(b.id);
  }

  List<CalendarUiEvent> _replaceOccurrence(
    List<CalendarUiEvent> events,
    CalendarUiEvent from,
    CalendarUiEvent to,
  ) {
    final key = calendarUiKey(from);
    var found = false;
    final result = events.map((ev) {
      if (calendarUiKey(ev) == key) {
        found = true;
        return to;
      }
      return ev;
    }).toList();
    if (!found) {
      return [...result, to];
    }
    return result;
  }

  CalendarUiEvent? _selectedEventAfterOccurrenceReplace(
    CalendarUiEvent? selected,
    CalendarUiEvent from,
    CalendarUiEvent to,
  ) {
    if (selected == null) return null;
    if (calendarUiKey(selected) == calendarUiKey(from)) return to;
    return selected;
  }

  CalendarUiEvent? _baselineAfterOccurrenceReplace({
    required CalendarUiEvent? baseline,
    required CalendarUiEvent from,
    required CalendarUiEvent to,
  }) {
    if (baseline == null) return null;
    if (calendarUiKey(baseline) == calendarUiKey(from)) return to;
    return baseline;
  }

  /// Returns UTC date boundaries for the current view using the user's timezone.
  (DateTime, DateTime) _dateRangeForView(
    DateTime anchorDate,
    CalendarViewMode mode,
  ) {
    final location = TimeZoneState.toLocation(
      _userRepository.currentUserSetting.timezone,
    );
    return calendarDateRangeUtcForView(
      anchorDate: anchorDate,
      viewMode: mode,
      location: location,
      weekStartsOn: _userRepository.currentUserSetting.startOfWeek,
    );
  }

  DateTime _shiftDate(int delta) {
    switch (state.viewMode) {
      case CalendarViewMode.week:
        return state.anchorDate.addDay(7 * delta);
      case CalendarViewMode.month:
        // Use the 1st of the month so e.g. Mar 31 + 1 month does not normalize
        // to May (invalid Apr 31 rolls forward in DateTime).
        final first = DateTime(state.anchorDate.year, state.anchorDate.month);
        return DateTime(first.year, first.month + delta);
      case CalendarViewMode.year:
        return DateTime(
          state.anchorDate.year + delta,
          state.anchorDate.month,
          state.anchorDate.day,
        );
    }
  }

  String _buildHolidaySettingsSignature(UserSetting setting) {
    final enabledTypes = [...setting.enabledHolidayTypes.map((e) => e.name)]
      ..sort();
    return [
      enabledTypes.join(','),
      setting.holidayState ?? '',
      setting.holidayReligion ?? '',
      setting.holidaySchoolState ?? '',
      setting.holidayLegalColor,
      setting.holidayReligiousColor,
      setting.holidaySchoolColor,
      setting.language.toLanguageTag(),
    ].join('|');
  }

  @override
  Future<void> close() async {
    await _appClockSubscription?.cancel();
    await _userSettingSubscription?.cancel();
    await _calendarGroupDeletedSubscription?.cancel();
    return super.close();
  }
}
