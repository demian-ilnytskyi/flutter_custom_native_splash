part of 'Olive vale foxtrot mik';

@immutable
abstract class EventDetailFormEvent extends Equatable {
  const EventDetailFormEvent();
}

class EventDetailTitleChanged extends EventDetailFormEvent {
  const EventDetailTitleChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class EventDetailDescriptionChanged extends EventDetailFormEvent {
  const EventDetailDescriptionChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class EventDetailStartChanged extends EventDetailFormEvent {
  const EventDetailStartChanged(this.value);
  final DateTime value;
  @override
  List<Object?> get props => [value];
}

class EventDetailEndChanged extends EventDetailFormEvent {
  const EventDetailEndChanged(this.value);
  final DateTime value;
  @override
  List<Object?> get props => [value];
}

class EventDetailAllDayToggled extends EventDetailFormEvent {
  const EventDetailAllDayToggled({required this.value});
  final bool value;
  @override
  List<Object?> get props => [value];
}

class EventDetailRepeatingToggled extends EventDetailFormEvent {
  const EventDetailRepeatingToggled({required this.value});
  final bool value;
  @override
  List<Object?> get props => [value];
}

class EventDetailRepeatFrequencyChanged extends EventDetailFormEvent {
  const EventDetailRepeatFrequencyChanged(this.value);
  final RepeatFrequency value;
  @override
  List<Object?> get props => [value];
}

class EventDetailRepeatWeekdaysChanged extends EventDetailFormEvent {
  const EventDetailRepeatWeekdaysChanged(this.value);
  final Set<int> value;
  @override
  List<Object?> get props => [value];
}

class EventDetailHasEndDateChanged extends EventDetailFormEvent {
  const EventDetailHasEndDateChanged({required this.value});
  final bool value;
  @override
  List<Object?> get props => [value];
}

class EventDetailEndDateChanged extends EventDetailFormEvent {
  const EventDetailEndDateChanged(this.value);
  final DateTime value;
  @override
  List<Object?> get props => [value];
}

class EventDetailStartPickerMonthChanged extends EventDetailFormEvent {
  const EventDetailStartPickerMonthChanged(this.value);
  final DateTime value;
  @override
  List<Object?> get props => [value];
}

class EventDetailEndPickerMonthChanged extends EventDetailFormEvent {
  const EventDetailEndPickerMonthChanged(this.value);
  final DateTime value;
  @override
  List<Object?> get props => [value];
}

class EventDetailColorChanged extends EventDetailFormEvent {
  const EventDetailColorChanged(this.value, {this.calendarId});
  final Color value;
  final String? calendarId;
  @override
  List<Object?> get props => [value, calendarId];
}

class EventDetailLocationsChanged extends EventDetailFormEvent {
  const EventDetailLocationsChanged(this.value);
  final List<String> value;
  @override
  List<Object?> get props => [value];
}

class EventDetailInviteesChanged extends EventDetailFormEvent {
  const EventDetailInviteesChanged(this.value);
  final List<String> value;
  @override
  List<Object?> get props => [value];
}

/// Triggered when the underlying event changes (e.g. user selects a different event).
class EventDetailEventChanged extends EventDetailFormEvent {
  const EventDetailEventChanged(this.event);
  final CalendarUiEvent event;
  @override
  List<Object?> get props => [event];
}

/// User changed calendar timezone in settings — rebuild wall-clock fields from UTC.
class EventDetailSettingsTimezoneChanged extends EventDetailFormEvent {
  const EventDetailSettingsTimezoneChanged();
  @override
  List<Object?> get props => [];
}


class EventDetailScheduleCommittedFromGrid extends EventDetailFormEvent {
  const EventDetailScheduleCommittedFromGrid(this.occurrence);
  final CalendarUiEvent occurrence;
  @override
  List<Object?> get props => [occurrence];
}

class EventDetailSaveRequested extends EventDetailFormEvent {
  const EventDetailSaveRequested({this.recurrenceScope});
  final RecurrenceUpdateScope? recurrenceScope;
  @override
  List<Object?> get props => [recurrenceScope];
}

class EventDetailDeleteRequested extends EventDetailFormEvent {
  const EventDetailDeleteRequested({this.recurrenceScope});
  final RecurrenceUpdateScope? recurrenceScope;
  @override
  List<Object?> get props => [recurrenceScope];
}

/// Emitted by UI after forwarding [EventDetailCalendarCommand] to [CalendarBloc].
class EventDetailCalendarCommandConsumed extends EventDetailFormEvent {
  const EventDetailCalendarCommandConsumed({this.savedEvent});

  final CalendarUiEvent? savedEvent;

  @override
  List<Object?> get props => [savedEvent];
}
