import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

CalendarBloc _throwCalendarBloc() =>
    throw StateError('Kilo romeo yankee fern north umber echo ');

@injectable
class CreateEventBloc extends SafeBloc<CreateEventFormEvent, CreateEventState> {
  CreateEventBloc({
    required CalendarRepository calendarRepository,
    required UserRepository userRepository,
    required TimeZoneCubit timeZoneCubit,
    @factoryParam CalendarBloc? calendarBloc,
  }) : _calendarRepository = calendarRepository,
       _userRepository = userRepository,
       _timeZoneCubit = timeZoneCubit,
       _calendarBloc = calendarBloc ?? _throwCalendarBloc(),
       super(
         CreateEventState.initial(
           initialDay:
               (calendarBloc ?? _throwCalendarBloc()).state.createEventDay,
           initialAllDay:
               (calendarBloc ?? _throwCalendarBloc()).state.createEventAllDay,
           initialSlotStart: (calendarBloc ?? _throwCalendarBloc())
               .state
               .createEventSlotStart,
         ),
       ) {
    on<CreateEventTitleChanged>(
      (e, emit) => emit(state.copyWith(title: e.value)),
    );
    on<CreateEventDescriptionChanged>(
      (e, emit) => emit(state.copyWith(description: e.value)),
    );
    on<CreateEventStartChanged>(_onStartChanged);
    on<CreateEventEndChanged>(_onEndChanged);
    on<CreateEventAllDayToggled>(_onAllDayToggled);
    on<CreateEventRepeatingToggled>(_onRepeatingToggled);
    on<CreateEventRepeatFrequencyChanged>(_onRepeatFrequencyChanged);
    on<CreateEventRepeatWeekdaysChanged>(
      (e, emit) => emit(state.copyWith(repeatWeekdays: e.value)),
    );
    on<CreateEventHasEndDateChanged>(_onHasEndDateChanged);
    on<CreateEventEndDateChanged>(
      (e, emit) => emit(
        state.copyWith(
          endDate: () => e.value,
          endPickerMonth: DateTime(e.value.year, e.value.month),
        ),
      ),
    );
    on<CreateEventStartPickerMonthChanged>(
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
    on<CreateEventEndPickerMonthChanged>(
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
    on<CreateEventColorChanged>((e, emit) {
      if (e.calendarId != null) {
        emit(
          state.copyWith(
            selectedColor: () => e.value,
            selectedCalendarId: () => e.calendarId!,
          ),
        );
      } else {
        // Color-only (no calendar id): keep a previously selected calendar; do
        // not null out selectedCalendarId (would fall back to default at submit).
        emit(state.copyWith(selectedColor: () => e.value));
      }
    });
    on<CreateEventLocationsChanged>(
      (e, emit) => emit(state.copyWith(selectedLocations: e.value)),
    );
    on<CreateEventInviteesChanged>(
      (e, emit) => emit(state.copyWith(selectedInvitees: e.value)),
    );
    on<CreateEventAllDayAnchorChanged>(_onAllDayAnchorChanged);
    on<CreateEventSlotChanged>(_onSlotChanged);
    on<CreateEventSubmitted>(_onSubmitted);

    _createDaySubscription = _calendarBloc.stream.listen((calendarState) {
      if (!calendarState.isCreateEventOpen) {
        _lastAllDayDayMs = null;
        _lastSlotMs = null;
        return;
      }

      if (calendarState.createEventAllDay &&
          calendarState.createEventDay != null) {
        final d = calendarState.createEventDay!;
        final dayMs = DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
        if (_lastAllDayDayMs != dayMs) {
          _lastAllDayDayMs = dayMs;
          _lastSlotMs = null;
          add(CreateEventAllDayAnchorChanged(d));
        }
        return;
      }

      if (calendarState.createEventSlotStart != null) {
        final slot = calendarState.createEventSlotStart!;
        final sm = slot.millisecondsSinceEpoch;
        if (_lastSlotMs != sm) {
          _lastSlotMs = sm;
          _lastAllDayDayMs = null;
          add(CreateEventSlotChanged(slot));
        }
      }
    });
  }

  final CalendarRepository _calendarRepository;
  final UserRepository _userRepository;
  final TimeZoneCubit _timeZoneCubit;
  final CalendarBloc _calendarBloc;
  late final StreamSubscription<CalendarState> _createDaySubscription;
  int? _lastAllDayDayMs;
  int? _lastSlotMs;

  void _onStartChanged(
    CreateEventStartChanged event,
    Emitter<CreateEventState> emit,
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
    CreateEventEndChanged event,
    Emitter<CreateEventState> emit,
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
    CreateEventRepeatFrequencyChanged event,
    Emitter<CreateEventState> emit,
  ) {
    var weekdays = state.repeatWeekdays;
    if (event.value == RepeatFrequency.weekly && weekdays.isEmpty) {
      weekdays = {state.startLocal.weekday};
    }
    emit(
      state.copyWith(repeatFrequency: event.value, repeatWeekdays: weekdays),
    );
  }

  void _onAllDayAnchorChanged(
    CreateEventAllDayAnchorChanged event,
    Emitter<CreateEventState> emit,
  ) {
    final d = DateTime(event.day.year, event.day.month, event.day.day);
    final weekdays =
        state.repeatFrequency == RepeatFrequency.weekly
            ? {d.weekday}
            : state.repeatWeekdays;
    emit(
      state.copyWith(
        isAllDay: true,
        startLocal: d,
        endLocal: d,
        startPickerMonth: DateTime(d.year, d.month),
        endPickerMonth: DateTime(d.year, d.month),
        repeatWeekdays: weekdays,
      ),
    );
  }

  void _onAllDayToggled(
    CreateEventAllDayToggled event,
    Emitter<CreateEventState> emit,
  ) {
    if (event.value) {
      final startDay = DateTime(
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
      );
      final endDay = DateTime(
        state.endLocal.year,
        state.endLocal.month,
        state.endLocal.day,
      );
      final normalizedEnd = endDay.isBefore(startDay) ? startDay : endDay;
      emit(
        state.copyWith(
          isAllDay: true,
          startLocal: startDay,
          endLocal: normalizedEnd,
          startPickerMonth: DateTime(startDay.year, startDay.month),
          endPickerMonth: DateTime(normalizedEnd.year, normalizedEnd.month),
        ),
      );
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
    CreateEventRepeatingToggled event,
    Emitter<CreateEventState> emit,
  ) {
    if (event.value) {
      emit(state.copyWith(isRepeating: true));
    } else {
      emit(state.copyWith(isRepeating: false));
    }
  }

  void _onSlotChanged(
    CreateEventSlotChanged event,
    Emitter<CreateEventState> emit,
  ) {
    final s = event.startLocal;
    final start = DateTime(s.year, s.month, s.day, s.hour);
    final end = start.add(const Duration(hours: 1));
    final weekdays =
        state.repeatFrequency == RepeatFrequency.weekly
            ? {start.weekday}
            : state.repeatWeekdays;
    emit(
      state.copyWith(
        isAllDay: false,
        startLocal: start,
        endLocal: end,
        startPickerMonth: DateTime(start.year, start.month),
        endPickerMonth: DateTime(end.year, end.month),
        repeatWeekdays: weekdays,
      ),
    );
  }

  void _onHasEndDateChanged(
    CreateEventHasEndDateChanged event,
    Emitter<CreateEventState> emit,
  ) {
    var endDate = state.endDate;
    if (event.value) endDate ??= state.endLocal;
    emit(
      state.copyWith(
        hasEndDate: event.value,
        endDate: () => endDate,
        endPickerMonth: endDate != null
            ? DateTime(endDate.year, endDate.month)
            : state.endPickerMonth,
      ),
    );
  }

  Future<void> _onSubmitted(
    CreateEventSubmitted event,
    Emitter<CreateEventState> emit,
  ) async {
    final title = state.title.trim();
    final description = state.description.trim();
    if (title.isEmpty) return;

    final user = _userRepository.currentUser;
    if (user.isEmpty) {
      emit(
        state.copyWith(
          status: CreateEventStatus.failure,
          failure: () => SomeFailure.unauthorized,
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: CreateEventStatus.submitting, failure: () => null),
    );

    // Only persist an explicit per-event color if the user actively picked one.
    // When null, list_calendar_events_v2 returns COALESCE(e.color, c.color),
    // so the event inherits its calendar's current color automatically.
    // Storing a derived fallback color here would confuse the server-side
    // backfill in ensure_user_calendar_groups (it matches on e.color to decide
    // which calendar group the event belongs to).
    final colorHexFormatted = colorToHex(state.selectedColor);

    // Use the latest timezone from user settings as the source of truth for
    // wall-clock -> UTC conversion at submit time. TimeZoneCubit can lag one
    // frame behind settings updates, which shifts newly created timed events.
    final settingsTimezone = _userRepository.currentUserSetting.timezone.trim();
    final calLoc = settingsTimezone.isNotEmpty
        ? TimeZoneState.toLocation(settingsTimezone)
        : _timeZoneCubit.state.location;
    late final DateTime submitStartUtc;
    late final DateTime submitEndUtc;
    if (state.isAllDay) {
      submitStartUtc = calendarAllDayFloatingStartUtc(
        state.startLocal.year,
        state.startLocal.month,
        state.startLocal.day,
      );
      submitEndUtc = calendarAllDayFloatingExclusiveEndUtcAfterLastDay(
        state.endLocal.year,
        state.endLocal.month,
        state.endLocal.day,
      );
    } else {
      final submitStartWall = state.startLocal;
      final submitEndWall = calendarTimedEndEnforcingMinimumDuration(
        submitStartWall,
        state.endLocal,
      );
      submitStartUtc = calendarWallClockDateTimeToUtc(submitStartWall, calLoc);
      submitEndUtc = calendarWallClockDateTimeToUtc(submitEndWall, calLoc);
    }

    final recurrenceRrule = state.isRepeating
        ? buildRruleString(
            frequency: state.repeatFrequency.name,
            daysOfWeek: state.repeatFrequency == RepeatFrequency.weekly
                ? (List<int>.from(state.repeatWeekdays)..sort())
                : null,
            endDate: state.hasEndDate ? state.endDate : null,
            startUtc: recurrenceRuleAnchorUtc(
              startWallClock: state.isAllDay
                  ? DateTime(
                      state.startLocal.year,
                      state.startLocal.month,
                      state.startLocal.day,
                    )
                  : state.startLocal,
              isAllDay: state.isAllDay,
              calendarLocation: calLoc,
            ),
          )
        : null;

    final result = await _calendarRepository.createEventForUser(
      ownerId: user.id,
      title: title,
      description: description.isEmpty ? null : description,
      location: state.selectedLocations.isNotEmpty
          ? state.selectedLocations.first
          : null,
      calendarId: state.selectedCalendarId,
      startUtc: submitStartUtc,
      endUtc: submitEndUtc,
      allDay: state.isAllDay,
      isRecurring: state.isRepeating,
      colorHex: colorHexFormatted,
      recurrenceRrule: recurrenceRrule,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CreateEventStatus.failure,
          failure: () => failure,
        ),
      ),
      (_) {
        emit(state.copyWith(status: CreateEventStatus.success));
        _calendarBloc.add(const CalendarBlocEvent.eventsLoadRequested());
        // Recurring series: hide create preview immediately (no flash on tap day).
        // Non-recurring: keep prior behavior — preview until real event appears in list.
        if (state.isRepeating) {
          _calendarBloc.add(const CalendarBlocEvent.createEventDismissed());
        } else {
          _calendarBloc.add(
            const CalendarBlocEvent.createEventDismissedKeepPreview(),
          );
        }
      },
    );
  }

  @override
  Future<void> close() async {
    await _createDaySubscription.cancel();
    return super.close();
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
