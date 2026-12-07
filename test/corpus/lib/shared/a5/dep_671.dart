import 'dep_657.dart';
import 'dep_658.dart';

/// [schedule] supplies [startUtc], [endUtc], and [isAllDay]; everything else from [content].
CalendarUiEvent calendarUiEventWithScheduleFrom({
  required CalendarUiEvent content,
  required CalendarUiEvent schedule,
}) {
  return CalendarUiEvent(
    id: content.id,
    calendarId: content.calendarId,
    title: content.title,
    description: content.description,
    location: content.location,
    coordinate: content.coordinate,
    startUtc: schedule.startUtc,
    endUtc: schedule.endUtc,
    isAllDay: schedule.isAllDay,
    isHoliday: content.isHoliday,
    color: content.color,
    recurrenceFrequency: content.recurrenceFrequency,
    recurrenceDaysOfWeek: content.recurrenceDaysOfWeek,
    recurrenceEndDate: content.recurrenceEndDate,
    templateStartUtc: content.templateStartUtc,
    templateEndUtc: content.templateEndUtc,
  );
}

/// Drag/resize payload: if the user is editing this occurrence in the side panel with a
/// live draft, persist only schedule changes — keep title, description, etc. from
/// [eventEditRevertBaseline] until they tap Save in the panel.
CalendarUiEvent eventUpdatePayloadAfterDrag({
  required CalendarUiEvent? eventEditRevertBaseline,
  required CalendarUiEvent? selectedEvent,
  required CalendarUiEvent updatedAfterDrag,
  required CalendarUiEvent previousOccurrenceFromGrid,
}) {
  final baseline = eventEditRevertBaseline;
  final sel = selectedEvent;
  if (baseline != null &&
      sel != null &&
      calendarUiKey(sel) == calendarUiKey(previousOccurrenceFromGrid)) {
    return calendarUiEventWithScheduleFrom(
      content: baseline,
      schedule: updatedAfterDrag,
    );
  }
  return updatedAfterDrag;
}
