import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:timezone/timezone.dart' show Location, TZDateTime;

/// Order of [DateTime.weekday] values (Mon=1 … Sun=7) for UI rows that should
/// match the calendar grid (Settings → week start).
List<int> weekdaysOrderedForCalendarGrid(StartOfWeekEnum weekStartsOn) {
  return switch (weekStartsOn) {
    StartOfWeekEnum.monday => const [
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
        DateTime.saturday,
        DateTime.sunday,
      ],
    StartOfWeekEnum.sunday => const [
        DateTime.sunday,
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
        DateTime.saturday,
      ],
  };
}

/// Empty cells before the 1st of the month in a 7-column grid (0..6).
int monthGridLeadingDays(
  DateTime firstDayOfMonth,
  StartOfWeekEnum weekStartsOn,
) {
  final w = firstDayOfMonth.weekday;
  return switch (weekStartsOn) {
    StartOfWeekEnum.monday => (w + 6) % 7,
    StartOfWeekEnum.sunday => w % 7,
  };
}

/// Local midnight at the start of the calendar week that contains [day].
DateTime weekContainingLocal(DateTime day, StartOfWeekEnum weekStartsOn) {
  final anchor = DateTime(day.year, day.month, day.day);
  return switch (weekStartsOn) {
    StartOfWeekEnum.monday => anchor.subtract(
        Duration(days: anchor.weekday - DateTime.monday),
      ),
    StartOfWeekEnum.sunday => anchor.subtract(
        Duration(days: anchor.weekday % 7),
      ),
  };
}

bool _overlapsTzHalfOpenRange(
  CalendarUiEvent e,
  TZDateTime rangeStart,
  TZDateTime rangeEnd,
  Location location,
) {
  late final TZDateTime startTz;
  late final TZDateTime endTz;
  if (e.isAllDay) {
    final suTz = TZDateTime.from(e.startUtc, location);
    final euTz = TZDateTime.from(e.endUtc, location);
    startTz = TZDateTime(location, suTz.year, suTz.month, suTz.day);
    endTz = TZDateTime(location, euTz.year, euTz.month, euTz.day);
    return endTz.isAfter(rangeStart) && startTz.isBefore(rangeEnd);
  } else {
    startTz = TZDateTime.from(e.startUtc, location);
    endTz = TZDateTime.from(e.endUtc, location);
  }
  return endTz.isAfter(rangeStart) && startTz.isBefore(rangeEnd);
}

/// Events overlapping a UTC half-open window (dashboard widgets, session cache).
List<CalendarUiEvent> calendarEventsOverlappingUtcRange(
  List<CalendarUiEvent> all,
  DateTime startUtc,
  DateTime endUtc,
  Location location,
) {
  final rangeStart = TZDateTime.from(startUtc, location);
  final rangeEnd = TZDateTime.from(endUtc, location);
  return all
      .where((e) => _overlapsTzHalfOpenRange(e, rangeStart, rangeEnd, location))
      .toList(growable: false);
}

/// Returns events that overlap with [day] (a calendar date).
List<CalendarUiEvent> eventsForDay(
  DateTime day,
  List<CalendarUiEvent> all,
  Location location,
) {
  final dayStartTz = TZDateTime(location, day.year, day.month, day.day);
  final dayEndTz = TZDateTime(location, day.year, day.month, day.day + 1);

  return all
      .where((e) => _overlapsTzHalfOpenRange(e, dayStartTz, dayEndTz, location))
      .toList(growable: false);
}

/// Same as [eventsForDay], with all-day events first then by start time.
List<CalendarUiEvent> eventsForDaySorted(
  DateTime day,
  List<CalendarUiEvent> all,
  Location location,
) {
  final dayEvents = eventsForDay(day, all, location)
    ..sort((a, b) {
      if (a.isAllDay != b.isAllDay) return a.isAllDay ? -1 : 1;
      return a.startInZone(location).compareTo(b.startInZone(location));
    });
  return dayEvents;
}

/// Drops events whose calendar is hidden in the current session filter.
List<CalendarUiEvent> filterEventsByHiddenCalendarIds(
  List<CalendarUiEvent> events,
  Set<String> hiddenCalendarIds,
) {
  if (hiddenCalendarIds.isEmpty) return events;
  return events
      .where((e) => !hiddenCalendarIds.contains(e.calendarId))
      .toList(growable: false);
}

/// UTC half-open fetch window around [anchorLocal] for calendar UIs.
///
/// When [extendToVisibleMonthGrid] is true, expands the window to cover the
/// month grid shown for [anchorLocal] (leading/trailing days included).
(DateTime startUtc, DateTime endUtc) calendarEventsFetchRangeUtc({
  required DateTime anchorLocal,
  required Location location,
  required StartOfWeekEnum weekStartsOn,
  required int pastDays,
  required int futureDays,
  bool extendToVisibleMonthGrid = false,
}) {
  final day = DateTime(anchorLocal.year, anchorLocal.month, anchorLocal.day);
  var start = TZDateTime(
    location,
    day.year,
    day.month,
    day.day - pastDays,
  );
  var end = TZDateTime(
    location,
    day.year,
    day.month,
    day.day + futureDays + 1,
  );

  if (extendToVisibleMonthGrid) {
    final (gridStart, gridEnd) = monthGridRange(anchorLocal, weekStartsOn);
    final gridStartTz = TZDateTime(
      location,
      gridStart.year,
      gridStart.month,
      gridStart.day,
    );
    final gridEndTz = TZDateTime(
      location,
      gridEnd.year,
      gridEnd.month,
      gridEnd.day,
    );
    if (gridStartTz.isBefore(start)) start = gridStartTz;
    if (gridEndTz.isAfter(end)) end = gridEndTz;
  }

  return (start.toUtc(), end.toUtc());
}

/// Up to 3 colors from the first events of [day] (year/month indicator dots).
List<Color> calendarDayEventIndicatorColors(
  DateTime day,
  List<CalendarUiEvent> events,
  Location location,
) {
  if (events.isEmpty) return const [];
  final colors = <Color>[];
  for (final e in eventsForDay(day, events, location)) {
    if (colors.length >= 3) break;
    colors.add(e.color ?? amber);
  }
  return colors;
}

/// Returns events that overlap with the week containing [anchorDate].
List<CalendarUiEvent> eventsForWeek(
  DateTime anchorDate,
  List<CalendarUiEvent> all,
  Location location,
  StartOfWeekEnum weekStartsOn,
) {
  final weekStart = weekContainingLocal(anchorDate, weekStartsOn);
  final weekStartTz = TZDateTime(
    location,
    weekStart.year,
    weekStart.month,
    weekStart.day,
  );
  final weekEndTz = TZDateTime(
    location,
    weekStart.year,
    weekStart.month,
    weekStart.day + 7,
  );

  return all
      .where(
        (e) => _overlapsTzHalfOpenRange(e, weekStartTz, weekEndTz, location),
      )
      .toList(growable: false);
}

/// Returns events that overlap with the month containing [anchorDate].
List<CalendarUiEvent> eventsForMonth(
  DateTime anchorDate,
  List<CalendarUiEvent> all,
  Location location,
  StartOfWeekEnum weekStartsOn,
) {
  final (gridStart, gridEnd) = monthGridRange(anchorDate, weekStartsOn);

  final tzStart = TZDateTime(
    location,
    gridStart.year,
    gridStart.month,
    gridStart.day,
  );
  final tzEnd = TZDateTime(location, gridEnd.year, gridEnd.month, gridEnd.day);

  return all
      .where((e) => _overlapsTzHalfOpenRange(e, tzStart, tzEnd, location))
      .toList(growable: false);
}

/// Returns month grid metrics used by both data loading and rendering.
///
/// [firstWeekday]: leading cells before the 1st (0 = first column is the 1st).
/// Column order follows [weekStartsOn] (Mon-first or Sun-first).
({DateTime gridStart, DateTime gridEnd, int firstWeekday, int weeks})
    monthGridLayout(DateTime anchorDate, StartOfWeekEnum weekStartsOn) {
  final firstDayOfMonth = DateTime(anchorDate.year, anchorDate.month);
  final firstWeekday = monthGridLeadingDays(firstDayOfMonth, weekStartsOn);
  final daysInMonth = DateTime(anchorDate.year, anchorDate.month + 1, 0).day;
  final totalCells = firstWeekday + daysInMonth;
  final weeks = (totalCells / 7).ceil();

  final gridStart = firstDayOfMonth.subtract(Duration(days: firstWeekday));
  final gridEnd = gridStart.add(Duration(days: weeks * 7));
  return (
    gridStart: gridStart,
    gridEnd: gridEnd,
    firstWeekday: firstWeekday,
    weeks: weeks,
  );
}

/// Returns the visible date range for the month grid.
(DateTime, DateTime) monthGridRange(
  DateTime anchorDate,
  StartOfWeekEnum weekStartsOn,
) {
  final layout = monthGridLayout(anchorDate, weekStartsOn);
  return (layout.gridStart, layout.gridEnd);
}
