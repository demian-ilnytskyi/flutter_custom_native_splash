import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'dep_638.dart';
import 'dep_667.dart';
import 'dep_658.dart';
import 'dep_659.dart';
import 'dep_668.dart';
import 'package:timezone/timezone.dart' show Location, TZDateTime;

part 'dep_669.dart';
part 'dep_670.dart';

/// Command emitted in state for UI to forward to [CalendarBloc] via BlocListener.
@immutable
abstract class EventDetailCalendarCommand extends Equatable {
  const EventDetailCalendarCommand();
}

class EventDetailCalendarUpdateCommand extends EventDetailCalendarCommand {
  const EventDetailCalendarUpdateCommand({
    required this.updated,
    this.recurrenceScope,
    this.occurrenceStartUtc,
  });

  final CalendarUiEvent updated;
  final RecurrenceUpdateScope? recurrenceScope;
  final DateTime? occurrenceStartUtc;

  @override
  List<Object?> get props => [updated, recurrenceScope, occurrenceStartUtc];
}

class EventDetailCalendarDeleteCommand extends EventDetailCalendarCommand {
  const EventDetailCalendarDeleteCommand({
    required this.event,
    this.recurrenceScope,
    this.occurrenceStartUtc,
  });

  final CalendarUiEvent event;
  final RecurrenceUpdateScope? recurrenceScope;
  final DateTime? occurrenceStartUtc;

  @override
  List<Object?> get props => [event, recurrenceScope, occurrenceStartUtc];
}

@injectable
class EventDetailBloc extends SafeBloc<EventDetailFormEvent, EventDetailState> {
  EventDetailBloc({
    required TimeZoneCubit timeZoneCubit,
    @factoryParam required CalendarUiEvent event,
  }) : _timeZoneCubit = timeZoneCubit,
       super(
         EventDetailState.fromEvent(
           event,
           calendarLocation: timeZoneCubit.state.location,
         ),
       ) {
    on<EventDetailTitleChanged>(
      (e, emit) => emit(state.copyWith(title: e.value)),
    );
    on<EventDetailDescriptionChanged>(
      (e, emit) => emit(state.copyWith(description: e.value)),
    );
    on<EventDetailStartChanged>(_onStartChanged);
    on<EventDetailEndChanged>(_onEndChanged);
    on<EventDetailAllDayToggled>(_onAllDayToggled);
    on<EventDetailRepeatingToggled>(_onRepeatingToggled);
    on<EventDetailRepeatFrequencyChanged>(_onRepeatFrequencyChanged);
    on<EventDetailRepeatWeekdaysChanged>(
      (e, emit) => emit(state.copyWith(repeatWeekdays: e.value)),
    );
    on<EventDetailHasEndDateChanged>(_onHasEndDateChanged);
    on<EventDetailEndDateChanged>(
      (e, emit) => emit(
        state.copyWith(
          endDate: () => e.value,
          endPickerMonth: DateTime(e.value.year, e.value.month),
        ),
      ),
    );
    on<EventDetailStartPickerMonthChanged>(
      (e, emit) => emit(
        state.copyWith(
          startPickerMonth: _clampMonth(
            e.value,
            DateTime(state.startLocal.year - 5),
            DateTime(state.startLocal.year + 5, 12, 31),
          ),
        ),
      ),
    );
    on<EventDetailEndPickerMonthChanged>(
      (e, emit) => emit(
        state.copyWith(
          endPickerMonth: _clampMonth(
            e.value,
            state.startLocal,
            DateTime(state.startLocal.year + 10),
          ),
        ),
      ),
    );
    on<EventDetailColorChanged>(
      (e, emit) => emit(
        state.copyWith(
          selectedColor: () => e.value,
          selectedCalendarId: e.calendarId != null ? () => e.calendarId! : null,
        ),
      ),
    );
    on<EventDetailLocationsChanged>(
      (e, emit) => emit(state.copyWith(selectedLocations: e.value)),
    );
    on<EventDetailInviteesChanged>(
      (e, emit) => emit(state.copyWith(selectedInvitees: e.value)),
    );
    on<EventDetailSaveRequested>(_onSaveRequested);
    on<EventDetailDeleteRequested>(_onDeleteRequested);
    on<EventDetailEventChanged>(_onEventChanged);
    on<EventDetailSettingsTimezoneChanged>(_onSettingsTimezoneChanged);
    on<EventDetailScheduleCommittedFromGrid>(_onScheduleCommittedFromGrid);
    on<EventDetailCalendarCommandConsumed>(_onCalendarCommandConsumed);
  }

  final TimeZoneCubit _timeZoneCubit;

  void _onScheduleCommittedFromGrid(
    EventDetailScheduleCommittedFromGrid event,
    Emitter<EventDetailState> emit,
  ) {
    final s = event.occurrence;
    // Rebuild schedule from the calendar occurrence (all-day ↔ timed, drag, etc.)
    // via [fromEvent], but keep unsaved repeat UI + title/description — otherwise
    // [fromEvent] resets [isRepeating] from [s.isRecurring] (Wiederholen drops),
    // and a shallow [copyWith] on only a few fields can desync all-day display.
    emit(
      EventDetailState.fromEvent(
        s,
        calendarLocation: _timeZoneCubit.state.location,
        selectedColor: state.selectedColor,
        selectedLocations: state.selectedLocations,
        selectedInvitees: state.selectedInvitees,
      ).copyWith(
        title: state.title,
        description: state.description,
        baselineInvitees: state.baselineInvitees,
        isRepeating: state.isRepeating,
        repeatFrequency: state.repeatFrequency,
        repeatWeekdays: state.repeatWeekdays,
        hasEndDate: state.hasEndDate,
        endDate: () => state.endDate,
        endPickerMonth: state.endPickerMonth,
      ),
    );
  }

  void _onCalendarCommandConsumed(
    EventDetailCalendarCommandConsumed event,
    Emitter<EventDetailState> emit,
  ) {
    emit(
      state.copyWith(
        calendarCommand: () => null,
        originalEvent: event.savedEvent ?? state.originalEvent,
        isSaving: false,
        baselineInvitees: List<String>.from(state.selectedInvitees),
      ),
    );
  }

  void _onStartChanged(
    EventDetailStartChanged event,
    Emitter<EventDetailState> emit,
  ) {
    var endLocal = state.endLocal;
    final v = event.value;
    final startDate = DateTime(v.year, v.month, v.day);
    final endDate = DateTime(endLocal.year, endLocal.month, endLocal.day);
    if (endDate.isBefore(startDate)) {
      endLocal = DateTime(
        v.year,
        v.month,
        v.day,
        endLocal.hour,
        endLocal.minute,
      );
    } else if (startDate.isAtSameMomentAs(endDate) && endLocal.isBefore(v)) {
      endLocal = v;
    }
    if (!state.isAllDay) {
      endLocal = calendarTimedEndEnforcingMinimumDuration(v, endLocal);
    }
    emit(
      state.copyWith(
        startLocal: v,
        endLocal: endLocal,
        startPickerMonth: DateTime(v.year, v.month),
      ),
    );
  }

  void _onEndChanged(
    EventDetailEndChanged event,
    Emitter<EventDetailState> emit,
  ) {
    var startLocal = state.startLocal;
    final v = event.value;
    final startDate = DateTime(
      startLocal.year,
      startLocal.month,
      startLocal.day,
    );
    final endDate = DateTime(v.year, v.month, v.day);
    if (startDate.isAfter(endDate)) {
      startLocal = DateTime(
        v.year,
        v.month,
        v.day,
        startLocal.hour,
        startLocal.minute,
      );
    } else if (startDate.isAtSameMomentAs(endDate) && startLocal.isAfter(v)) {
      startLocal = v;
    }
    final endLocal = state.isAllDay
        ? v
        : calendarTimedEndEnforcingMinimumDuration(startLocal, v);
    emit(
      state.copyWith(
        startLocal: startLocal,
        endLocal: endLocal,
        endPickerMonth: DateTime(v.year, v.month),
      ),
    );
  }

  void _onRepeatFrequencyChanged(
    EventDetailRepeatFrequencyChanged event,
    Emitter<EventDetailState> emit,
  ) {
    var weekdays = state.repeatWeekdays;
    if (event.value == RepeatFrequency.weekly && weekdays.isEmpty) {
      weekdays = {state.startLocal.weekday};
    }
    emit(
      state.copyWith(repeatFrequency: event.value, repeatWeekdays: weekdays),
    );
  }

  void _onHasEndDateChanged(
    EventDetailHasEndDateChanged event,
    Emitter<EventDetailState> emit,
  ) {
    var endDate = state.endDate;
    if (event.value) endDate ??= state.originalEvent.endLocal;
    emit(
      state.copyWith(
        hasEndDate: event.value,
        endDate: () => endDate,
        endPickerMonth: endDate != null
            ? DateTime(endDate.year, endDate.month)
            : null,
      ),
    );
  }

  void _onAllDayToggled(
    EventDetailAllDayToggled event,
    Emitter<EventDetailState> emit,
  ) {
    if (event.value) {
      emit(state.copyWith(isAllDay: true));
    } else {
      final next = state.copyWith(isAllDay: false);
      final endAdj = calendarTimedEndEnforcingMinimumDuration(
        next.startLocal,
        next.endLocal,
      );
      emit(next.copyWith(endLocal: endAdj));
    }
  }

  void _onRepeatingToggled(
    EventDetailRepeatingToggled event,
    Emitter<EventDetailState> emit,
  ) {
    if (event.value) {
      emit(state.copyWith(isRepeating: true));
    } else {
      emit(state.copyWith(isRepeating: false));
    }
  }

  void _onSettingsTimezoneChanged(
    EventDetailSettingsTimezoneChanged event,
    Emitter<EventDetailState> emit,
  ) {
    if (state.hasChanges) return;
    emit(
      EventDetailState.fromEvent(
        state.originalEvent,
        calendarLocation: _timeZoneCubit.state.location,
        selectedColor: state.selectedColor,
        selectedLocations: state.selectedLocations.isNotEmpty
            ? state.selectedLocations
            : null,
        selectedInvitees: state.selectedInvitees,
      ),
    );
  }

  void _onEventChanged(
    EventDetailEventChanged event,
    Emitter<EventDetailState> emit,
  ) {
    final newEvent = event.event;
    final o = state.originalEvent;

    if (o.id != newEvent.id) {
      emit(
        EventDetailState.fromEvent(
          newEvent,
          calendarLocation: _timeZoneCubit.state.location,
        ),
      );
      return;
    }

    final scheduleChanged =
        o.isAllDay != newEvent.isAllDay ||
        !o.startUtc.isAtSameMomentAs(newEvent.startUtc) ||
        !o.endUtc.isAtSameMomentAs(newEvent.endUtc);
    if (scheduleChanged) {
      emit(
        EventDetailState.fromEvent(
          newEvent,
          calendarLocation: _timeZoneCubit.state.location,
          selectedColor: state.selectedColor,
          selectedLocations: state.selectedLocations.isNotEmpty
              ? state.selectedLocations
              : null,
          selectedInvitees: state.selectedInvitees,
        ),
      );
      return;
    }

    // Same schedule: sync colour / calendar from server (e.g. calendar group colour
    // edited while this panel is open).
    final metadataChanged =
        o.calendarId != newEvent.calendarId ||
        _calendarUiAccentDiffers(o.color, newEvent.color);
    if (!metadataChanged) return;

    emit(
      EventDetailState.fromEvent(
        newEvent,
        calendarLocation: _timeZoneCubit.state.location,
        selectedLocations: state.selectedLocations.isNotEmpty
            ? state.selectedLocations
            : null,
        selectedInvitees: state.selectedInvitees,
      ).copyWith(
        title: state.title,
        description: state.description,
        baselineInvitees: state.baselineInvitees,
        isRepeating: state.isRepeating,
        repeatFrequency: state.repeatFrequency,
        repeatWeekdays: state.repeatWeekdays,
        hasEndDate: state.hasEndDate,
        endDate: () => state.endDate,
        endPickerMonth: state.endPickerMonth,
      ),
    );
  }

  void _onSaveRequested(
    EventDetailSaveRequested event,
    Emitter<EventDetailState> emit,
  ) {
    if (!state.hasChanges) return;

    if (state.originalEvent.isHoliday) return;

    emit(state.copyWith(isSaving: true));

    String? freq;
    List<int>? days;
    DateTime? end;
    if (state.isRepeating) {
      freq = state.repeatFrequency.name;
      days = state.repeatFrequency == RepeatFrequency.weekly
          ? (List<int>.from(state.repeatWeekdays)..sort())
          : null;
      end = state.hasEndDate ? state.endDate : null;
    }

    final eventVenue = state.selectedLocations.isNotEmpty
        ? state.selectedLocations.first
        : null;
    final calLoc = state.calendarLocation;
    late final DateTime startUtcSubmit;
    late final DateTime endUtcSubmit;
    if (state.isAllDay) {
      startUtcSubmit = calendarAllDayFloatingStartUtc(
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
      );
      endUtcSubmit = calendarAllDayFloatingExclusiveEndUtcAfterLastDay(
        state.endLocal.year,
        state.endLocal.month,
        state.endLocal.day,
      );
    } else {
      final endWall = calendarTimedEndEnforcingMinimumDuration(
        state.startLocal,
        state.endLocal,
      );
      startUtcSubmit = calendarWallClockDateTimeToUtc(state.startLocal, calLoc);
      endUtcSubmit = calendarWallClockDateTimeToUtc(endWall, calLoc);
    }

    final updated = CalendarUiEvent(
      id: state.originalEvent.id,
      calendarId: state.selectedCalendarId,
      title: state.title,
      description: state.description.isEmpty ? null : state.description,
      location: eventVenue,
      coordinate: state.originalEvent.coordinate,
      startUtc: startUtcSubmit,
      endUtc: endUtcSubmit,
      isAllDay: state.isAllDay,
      isHoliday: state.originalEvent.isHoliday,
      color: state.selectedColor ?? state.originalEvent.color,
      recurrenceFrequency: freq,
      recurrenceDaysOfWeek: days,
      recurrenceEndDate: end,
    );

    final scope = state.originalEvent.isRecurring
        ? event.recurrenceScope
        : null;
    final occurrenceStartUtc = scope == RecurrenceUpdateScope.thisOnly
        ? state.originalEvent.startUtc
        : null;

    var startUtc = startUtcSubmit;
    var endUtc = endUtcSubmit;
    if (scope == RecurrenceUpdateScope.all &&
        (state.originalEvent.templateStartUtc != null ||
            state.originalEvent.templateEndUtc != null)) {
      final templateStart =
          state.originalEvent.templateStartUtc ?? state.originalEvent.startUtc;
      final templateEnd =
          state.originalEvent.templateEndUtc ?? state.originalEvent.endUtc;
      final orig = state.originalEvent;
      final startDelta = startUtcSubmit.difference(orig.startUtc);
      final endDelta = endUtcSubmit.difference(orig.endUtc);
      startUtc = templateStart.add(startDelta);
      endUtc = templateEnd.add(endDelta);
      if (!state.isAllDay) {
        if (!endUtc.isAfter(startUtc) ||
            endUtc.difference(startUtc) < kCalendarMinimumTimedEventDuration) {
          endUtc = startUtc.add(kCalendarMinimumTimedEventDuration);
        }
      }
    }

    final updatedWithTimes = CalendarUiEvent(
      id: updated.id,
      calendarId: updated.calendarId,
      title: updated.title,
      description: updated.description,
      location: updated.location,
      coordinate: updated.coordinate,
      startUtc: startUtc,
      endUtc: endUtc,
      isAllDay: updated.isAllDay,
      isHoliday: updated.isHoliday,
      color: updated.color,
      recurrenceFrequency: updated.recurrenceFrequency,
      recurrenceDaysOfWeek: updated.recurrenceDaysOfWeek,
      recurrenceEndDate: updated.recurrenceEndDate,
      templateStartUtc: state.originalEvent.templateStartUtc,
      templateEndUtc: state.originalEvent.templateEndUtc,
    );

    emit(
      state.copyWith(
        calendarCommand: () => EventDetailCalendarUpdateCommand(
          updated: updatedWithTimes,
          recurrenceScope: scope,
          occurrenceStartUtc: occurrenceStartUtc,
        ),
      ),
    );
  }

  void _onDeleteRequested(
    EventDetailDeleteRequested event,
    Emitter<EventDetailState> emit,
  ) {
    if (state.originalEvent.isHoliday) return;

    final scope = event.recurrenceScope;
    final occurrenceStartUtc = scope == RecurrenceUpdateScope.thisOnly
        ? state.originalEvent.startUtc
        : null;

    emit(
      state.copyWith(
        isSaving: true,
        calendarCommand: () => EventDetailCalendarDeleteCommand(
          event: state.originalEvent,
          recurrenceScope: scope,
          occurrenceStartUtc: occurrenceStartUtc,
        ),
      ),
    );
  }

  DateTime _clampMonth(DateTime value, DateTime firstDate, DateTime lastDate) {
    final month = DateTime(value.year, value.month);
    final firstMonth = DateTime(firstDate.year, firstDate.month);
    final lastMonth = DateTime(lastDate.year, lastDate.month);
    if (month.isBefore(firstMonth)) return firstMonth;
    if (month.isAfter(lastMonth)) return lastMonth;
    return month;
  }
}

bool _calendarUiAccentDiffers(Color? a, Color? b) {
  if (a == null && b == null) return false;
  if (a == null || b == null) return true;
  return a.toARGB32() != b.toARGB32();
}

CalendarUiEvent calendarUiEventDraftPreviewFromDetailState(
  EventDetailState state,
) {
  final saved = state.originalEvent;
  final eventVenue = state.selectedLocations.isNotEmpty
      ? state.selectedLocations.first
      : null;
  final calLoc = state.calendarLocation;
  late final DateTime startUtc;
  late final DateTime endUtc;
  if (state.isAllDay) {
    startUtc = calendarAllDayFloatingStartUtc(
      state.startLocal.year,
      state.startLocal.month,
      state.startLocal.day,
    );
    endUtc = calendarAllDayFloatingExclusiveEndUtcAfterLastDay(
      state.endLocal.year,
      state.endLocal.month,
      state.endLocal.day,
    );
  } else {
    final endWall = calendarTimedEndEnforcingMinimumDuration(
      state.startLocal,
      state.endLocal,
    );
    startUtc = calendarWallClockDateTimeToUtc(state.startLocal, calLoc);
    endUtc = calendarWallClockDateTimeToUtc(endWall, calLoc);
  }

  return CalendarUiEvent(
    id: saved.id,
    calendarId: state.selectedCalendarId,
    title: state.title,
    description: state.description.isEmpty ? null : state.description,
    location: eventVenue,
    coordinate: saved.coordinate,
    startUtc: startUtc,
    endUtc: endUtc,
    isAllDay: state.isAllDay,
    isHoliday: saved.isHoliday,
    color: state.selectedColor ?? saved.color,
    recurrenceFrequency: saved.recurrenceFrequency,
    recurrenceDaysOfWeek: saved.recurrenceDaysOfWeek,
    recurrenceEndDate: saved.recurrenceEndDate,
    templateStartUtc: saved.templateStartUtc,
    templateEndUtc: saved.templateEndUtc,
  );
}
