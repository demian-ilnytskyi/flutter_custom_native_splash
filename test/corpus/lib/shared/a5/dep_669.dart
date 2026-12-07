part of 'Olive vale foxtrot mik';

@immutable
class EventDetailState extends Equatable {
  const EventDetailState({
    required this.originalEvent,
    required this.calendarLocation,
    required this.title,
    required this.description,
    required this.startLocal,
    required this.endLocal,
    required this.isAllDay,
    required this.isRepeating,
    required this.repeatFrequency,
    required this.repeatWeekdays,
    required this.hasEndDate,
    required this.startPickerMonth,
    required this.endPickerMonth,
    required this.selectedCalendarId,
    required this.selectedLocations,
    required this.selectedInvitees,
    required this.baselineInvitees,
    this.endDate,
    this.selectedColor,
    this.calendarCommand,
    this.isSaving = false,
  });

  factory EventDetailState.fromEvent(
    CalendarUiEvent event, {
    required Location calendarLocation,
    Color? selectedColor,
    List<String>? selectedLocations,
    List<String> selectedInvitees = const [],
  }) {
    final isAllDay = event.isAllDay;
    final isRepeating = event.isRecurring;
    final wall = _eventWallClockBaseline(event, calendarLocation);
    final startWall = wall.start;
    final endWall = wall.end;

    return EventDetailState(
      originalEvent: event,
      calendarLocation: calendarLocation,
      title: event.title,
      description: event.description ?? '',
      startLocal: startWall,
      endLocal: endWall,
      isAllDay: isAllDay,
      isRepeating: isRepeating,
      repeatFrequency: parseRepeatFrequency(event.recurrenceFrequency),
      repeatWeekdays:
          event.recurrenceDaysOfWeek?.toSet() ?? {startWall.weekday},
      hasEndDate: event.recurrenceEndDate != null,
      endDate: event.recurrenceEndDate != null
          ? DateTime(
              event.recurrenceEndDate!.year,
              event.recurrenceEndDate!.month,
              event.recurrenceEndDate!.day,
            )
          : DateTime(endWall.year, endWall.month, endWall.day),
      startPickerMonth: DateTime(startWall.year, startWall.month),
      endPickerMonth: DateTime(
        (event.recurrenceEndDate ?? endWall).year,
        (event.recurrenceEndDate ?? endWall).month,
      ),
      selectedColor: selectedColor,
      selectedCalendarId: event.calendarId,
      selectedLocations: selectedLocations ??
          (event.location != null && event.location!.trim().isNotEmpty
              ? [event.location!]
              : []),
      selectedInvitees: selectedInvitees,
      baselineInvitees: List<String>.from(selectedInvitees),
    );
  }

  final CalendarUiEvent originalEvent;

  /// User-selected calendar IANA zone for interpreting [startLocal] / [endLocal].
  final Location calendarLocation;

  final String title;
  final String description;

  /// Wall-clock start as picked by the user for [calendarLocation] (naive fields).
  final DateTime startLocal;

  /// Wall-clock end (timed), or **inclusive** last calendar day for all-day.
  final DateTime endLocal;

  final bool isAllDay;
  final bool isRepeating;
  final RepeatFrequency repeatFrequency;
  final Set<int> repeatWeekdays;
  final bool hasEndDate;
  final DateTime? endDate;
  final DateTime startPickerMonth;
  final DateTime endPickerMonth;
  final Color? selectedColor;

  /// Event target calendar (group); drives picker when multiple groups share a color.
  final String selectedCalendarId;
  final List<String> selectedLocations;
  final List<String> selectedInvitees;

  /// Invitees at form open (or after save); [CalendarUiEvent] has no invitee field.
  final List<String> baselineInvitees;
  final EventDetailCalendarCommand? calendarCommand;
  final bool isSaving;

  bool get hasChanges {
    final e = originalEvent;
    final base = _eventWallClockBaseline(e, calendarLocation);
    if (title != e.title) return true;
    if (description != (e.description ?? '')) return true;
    if (isAllDay != e.isAllDay) return true;
    if (!_wallClockFieldsEqual(startLocal, base.start)) return true;
    if (!_wallClockFieldsEqual(endLocal, base.end)) return true;
    if (selectedCalendarId != e.calendarId) return true;
    if (_eventDetailEffectiveColorDiffers(selectedColor, e.color)) return true;
    if (isRepeating != e.isRecurring) return true;
    if (repeatFrequency != parseRepeatFrequency(e.recurrenceFrequency)) {
      return true;
    }
    final origWeekdays =
        e.recurrenceDaysOfWeek?.toSet() ?? {base.start.weekday};
    if (repeatWeekdays.length != origWeekdays.length ||
        repeatWeekdays.any((d) => !origWeekdays.contains(d))) {
      return true;
    }
    if (hasEndDate != (e.recurrenceEndDate != null)) return true;
    if (hasEndDate && e.recurrenceEndDate != null && endDate != null) {
      final origEnd = DateTime(
        e.recurrenceEndDate!.year,
        e.recurrenceEndDate!.month,
        e.recurrenceEndDate!.day,
      );
      if (endDate!.year != origEnd.year ||
          endDate!.month != origEnd.month ||
          endDate!.day != origEnd.day) {
        return true;
      }
    }
    final origLocation = e.location;
    final newLocation =
        selectedLocations.isNotEmpty ? selectedLocations.first : null;
    if ((origLocation ?? '') != (newLocation ?? '')) return true;
    if (!_eventDetailInviteesEqual(selectedInvitees, baselineInvitees)) {
      return true;
    }
    return false;
  }

  EventDetailState copyWith({
    CalendarUiEvent? originalEvent,
    Location? calendarLocation,
    String? title,
    String? description,
    DateTime? startLocal,
    DateTime? endLocal,
    bool? isAllDay,
    bool? isRepeating,
    RepeatFrequency? repeatFrequency,
    Set<int>? repeatWeekdays,
    bool? hasEndDate,
    DateTime? Function()? endDate,
    DateTime? startPickerMonth,
    DateTime? endPickerMonth,
    Color? Function()? selectedColor,
    String? Function()? selectedCalendarId,
    List<String>? selectedLocations,
    List<String>? selectedInvitees,
    List<String>? baselineInvitees,
    EventDetailCalendarCommand? Function()? calendarCommand,
    bool? isSaving,
  }) {
    return EventDetailState(
      originalEvent: originalEvent ?? this.originalEvent,
      calendarLocation: calendarLocation ?? this.calendarLocation,
      title: title ?? this.title,
      description: description ?? this.description,
      startLocal: startLocal ?? this.startLocal,
      endLocal: endLocal ?? this.endLocal,
      isAllDay: isAllDay ?? this.isAllDay,
      isRepeating: isRepeating ?? this.isRepeating,
      repeatFrequency: repeatFrequency ?? this.repeatFrequency,
      repeatWeekdays: repeatWeekdays ?? this.repeatWeekdays,
      hasEndDate: hasEndDate ?? this.hasEndDate,
      endDate: endDate != null ? endDate() : this.endDate,
      startPickerMonth: startPickerMonth ?? this.startPickerMonth,
      endPickerMonth: endPickerMonth ?? this.endPickerMonth,
      selectedColor:
          selectedColor != null ? selectedColor() : this.selectedColor,
      selectedCalendarId: selectedCalendarId != null
          ? selectedCalendarId()!
          : this.selectedCalendarId,
      selectedLocations: selectedLocations ?? this.selectedLocations,
      selectedInvitees: selectedInvitees ?? this.selectedInvitees,
      baselineInvitees: baselineInvitees ?? this.baselineInvitees,
      calendarCommand:
          calendarCommand != null ? calendarCommand() : this.calendarCommand,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
        originalEvent,
        calendarLocation,
        title,
        description,
        startLocal,
        endLocal,
        isAllDay,
        isRepeating,
        repeatFrequency,
        repeatWeekdays,
        hasEndDate,
        endDate,
        startPickerMonth,
        endPickerMonth,
        selectedColor,
        selectedCalendarId,
        selectedLocations,
        selectedInvitees,
        baselineInvitees,
        calendarCommand,
        isSaving,
      ];
}

({DateTime start, DateTime end}) _eventWallClockBaseline(
  CalendarUiEvent e,
  Location loc,
) {
  if (e.isAllDay) {
    final su = e.startUtc.toUtc();
    final eu = e.endUtc.toUtc();
    final startDay = DateTime(su.year, su.month, su.day);
    final endBoundary = DateTime(eu.year, eu.month, eu.day);
    final lastIncl = calendarAllDayLastIncludedLocal(startDay, endBoundary);
    final endDay = DateTime(lastIncl.year, lastIncl.month, lastIncl.day);
    return (start: startDay, end: endDay);
  }
  final sz = TZDateTime.from(e.startUtc.toUtc(), loc);
  final ez = TZDateTime.from(e.endUtc.toUtc(), loc);
  return (
    start: DateTime(
      sz.year,
      sz.month,
      sz.day,
      sz.hour,
      sz.minute,
      sz.second,
      sz.millisecond,
      sz.microsecond,
    ),
    end: DateTime(
      ez.year,
      ez.month,
      ez.day,
      ez.hour,
      ez.minute,
      ez.second,
      ez.millisecond,
      ez.microsecond,
    ),
  );
}

bool _wallClockFieldsEqual(DateTime a, DateTime b) =>
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day &&
    a.hour == b.hour &&
    a.minute == b.minute &&
    a.second == b.second &&
    a.millisecond == b.millisecond &&
    a.microsecond == b.microsecond;

bool _eventDetailEffectiveColorDiffers(Color? selected, Color? baseline) {
  final effectiveArgb = _eventDetailColorArgb32OrNull(selected ?? baseline);
  final baselineArgb = _eventDetailColorArgb32OrNull(baseline);
  return effectiveArgb != baselineArgb;
}

int? _eventDetailColorArgb32OrNull(Color? c) =>
    c == null ? null : _eventDetailColorArgb32(c);

int _eventDetailColorArgb32(Color c) =>
    ((c.a * 255.0).round() & 0xff) << 24 |
    ((c.r * 255.0).round() & 0xff) << 16 |
    ((c.g * 255.0).round() & 0xff) << 8 |
    ((c.b * 255.0).round() & 0xff);

bool _eventDetailInviteesEqual(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
