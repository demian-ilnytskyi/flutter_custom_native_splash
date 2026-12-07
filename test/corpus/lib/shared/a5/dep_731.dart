import 'dep_645.dart';
import 'dep_732.dart';
import 'dep_655.dart';
import 'dep_658.dart';
import 'package:timezone/timezone.dart' show Location, TZDateTime;

/// All-day events only — same overlap rule as [eventsForDay] (display timezone).
List<CalendarUiEvent> allDayEventsForDay(
  DateTime day,
  List<CalendarUiEvent> events,
  Location location,
) {
  return eventsForDay(
    day,
    events,
    location,
  ).where((e) => e.isAllDay).toList(growable: false);
}

/// Formats time range for display. [start] and [end] must be in local time.
String formatTimeRange({
  required String localeTag,
  required TimeFormatEnum timeFormat,
  required DateTime start,
  required DateTime end,
}) {
  final formatter = UserSetting.timeFormatForLocale(timeFormat, localeTag);
  return '${formatter.format(start)} - ${formatter.format(end)}';
}

/// Label for one timed slice rendered on week/day grids.
///
/// When the event spans at most **two** consecutive calendar days in
/// [location] (same calendar day or overnight into the next), shows the **full**
/// logical start–end so midnight splits match the detail panel (e.g.
/// `22:00–01:00` on both segments). Longer multi-day events keep per-slice times
/// so intermediate columns are not misleading.
String formatTimedSliceTimeRangeForGrid({
  required String localeTag,
  required TimeFormatEnum timeFormat,
  required CalendarUiEvent event,
  required Location location,
  required DateTime sliceStart,
  required DateTime sliceEnd,
}) {
  final fullStart = event.startInZone(location);
  final fullEnd = event.endInZone(location);

  final startDay = DateTime(fullStart.year, fullStart.month, fullStart.day);
  final endDay = DateTime(fullEnd.year, fullEnd.month, fullEnd.day);
  final spanDays = endDay.difference(startDay).inDays;

  if (spanDays <= 1) {
    return formatTimeRange(
      localeTag: localeTag,
      timeFormat: timeFormat,
      start: fullStart,
      end: fullEnd,
    );
  }

  return formatTimeRange(
    localeTag: localeTag,
    timeFormat: timeFormat,
    start: sliceStart,
    end: sliceEnd,
  );
}

int minutesBetween(DateTime a, DateTime b) {
  return b.difference(a).inMinutes;
}

/// Minutes from midnight (0..1439). Use for vertical position so DST does not shift events.
int minutesOfDay(DateTime dateTime) {
  return dateTime.hour * 60 + dateTime.minute;
}

/// Pixel gap from hour divider lines in week/day timed grids when [start]/[end]
/// falls exactly on :00 (local time). See [calendarTimedStartOnGridHour] /
/// [calendarTimedEndOnGridHour].
const double kCalendarTimedGridSlotInsetPx = 4;

/// Minimum timed chip height so taps remain usable on dense grids.
const double kWeekTimedEventMinHeightPx = 22;

/// True when [start] is on a grid hour, e.g. 07:00 but not 06:59.
bool calendarTimedStartOnGridHour(DateTime start) {
  return start.minute == 0 && start.second == 0 && start.microsecond == 0;
}

/// True when [end] is on a grid hour, e.g. 04:00 but not 04:01.
bool calendarTimedEndOnGridHour(DateTime end) {
  return end.minute == 0 && end.second == 0 && end.microsecond == 0;
}

/// True if any non–all-day event overlaps the hour block [day+hour, day+hour+1)
/// in [location].
bool timedSlotHasTimedOverlap(
  DateTime day,
  int hour,
  List<CalendarUiEvent> events,
  Location location,
) {
  final slotStart = TZDateTime(location, day.year, day.month, day.day, hour);
  final slotEnd = TZDateTime(location, day.year, day.month, day.day, hour + 1);
  return events.any((e) {
    if (e.isAllDay) return false;
    final s = e.startInZone(location);
    final ed = e.endInZone(location);
    return ed.isAfter(slotStart) && s.isBefore(slotEnd);
  });
}
