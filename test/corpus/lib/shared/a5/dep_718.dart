import 'empty_stub.dart';
import 'package:timezone/timezone.dart' show Location;

bool allDayMultiDayBarCalendarOverlapsWeek(
  CalendarUiEvent event,
  DateTime weekStart,
  DateTime weekEnd,
  Location location,
) {
  final weekStartDay = DateTime(weekStart.year, weekStart.month, weekStart.day);
  final weekLastMoment = weekEnd.subtract(const Duration(days: 1));
  final weekLastDay = DateTime(
    weekLastMoment.year,
    weekLastMoment.month,
    weekLastMoment.day,
  );

  final eventStartDay = event.allDayStartDateInZone(location);
  final endBoundary = event.allDayEndExclusiveDateInZone(location);
  final lastIncl = calendarAllDayLastIncludedLocal(eventStartDay, endBoundary);
  final eventLastDay = DateTime(lastIncl.year, lastIncl.month, lastIncl.day);

  final segStart =
      eventStartDay.isBefore(weekStartDay) ? weekStartDay : eventStartDay;
  final segEnd = eventLastDay.isAfter(weekLastDay) ? weekLastDay : eventLastDay;
  return !segStart.isAfter(segEnd);
}

/// Result of laying out a multi-day all-day bar within a week grid.
class LaidOutMultiDayBar {
  const LaidOutMultiDayBar({
    required this.event,
    required this.startCol,
    required this.endCol,
    required this.lane,
  });

  final CalendarUiEvent event;
  final int startCol; // 0..6 (same order as week columns)
  final int endCol;
  final int lane; // 0..N (vertical track)
}

/// Places multi-day all-day events into non-overlapping vertical lanes.
///
/// [weekStart] / [weekEnd] must be local date boundaries for the rendered week.
/// Columns align with [weekStart]..[weekEnd): column 0 is [weekStart]'s calendar day.
List<LaidOutMultiDayBar> layoutMultiDayBarsForWeek({
  required DateTime weekStart,
  required DateTime weekEnd,
  required List<CalendarUiEvent> events,
  required Location location,
}) {
  if (events.isEmpty) return const [];

  final eligible = events.where((e) {
    if (!e.isAllDay) return true;
    return allDayMultiDayBarCalendarOverlapsWeek(
        e, weekStart, weekEnd, location);
  }).toList();
  if (eligible.isEmpty) return const [];

  /// Column indices 0..6 for this [event] clipped to [weekStart]..[weekEnd).
  (int startCol, int endCol) spanColsFor(CalendarUiEvent event) {
    final weekStartDay =
        DateTime(weekStart.year, weekStart.month, weekStart.day);

    if (!event.isAllDay) {
      final effStart =
          event.startLocal.isBefore(weekStart) ? weekStart : event.startLocal;
      var effEnd = event.endLocal;
      if (effEnd.isAfter(weekEnd)) {
        effEnd = weekEnd;
      }
      final startDay = DateTime(effStart.year, effStart.month, effStart.day);
      final endProbe = effEnd.subtract(const Duration(minutes: 1));
      final endDay = DateTime(endProbe.year, endProbe.month, endProbe.day);

      final s = startDay.difference(weekStartDay).inDays;
      var eCol = endDay.difference(weekStartDay).inDays;
      if (eCol < s) eCol = s;
      return (s, eCol);
    }

    // All-day: intersect local calendar-day range with this row's week (DST-safe).
    final weekLastMoment = weekEnd.subtract(const Duration(days: 1));
    final weekLastDay = DateTime(
      weekLastMoment.year,
      weekLastMoment.month,
      weekLastMoment.day,
    );

    final eventStartDay = event.allDayStartDateInZone(location);
    final endBoundary = event.allDayEndExclusiveDateInZone(location);
    final lastIncl =
        calendarAllDayLastIncludedLocal(eventStartDay, endBoundary);
    final eventLastDay = DateTime(lastIncl.year, lastIncl.month, lastIncl.day);

    final segStartDay =
        eventStartDay.isBefore(weekStartDay) ? weekStartDay : eventStartDay;
    final segEndDay =
        eventLastDay.isAfter(weekLastDay) ? weekLastDay : eventLastDay;

    // Columns follow this row's dates: 0 = first displayed calendar day.
    final startCol = segStartDay.difference(weekStartDay).inDays;
    final endCol = segEndDay.difference(weekStartDay).inDays;
    return (startCol, endCol < startCol ? startCol : endCol);
  }

  int barLengthCols(CalendarUiEvent e) {
    final (s, eCol) = spanColsFor(e);
    return eCol - s;
  }

  final sorted = [...eligible]..sort((a, b) {
      final (aStart, _) = spanColsFor(a);
      final (bStart, _) = spanColsFor(b);
      final c = aStart.compareTo(bStart);
      if (c != 0) return c;
      // Longer bars first helps reduce fragmentation.
      final aLen = barLengthCols(a);
      final bLen = barLengthCols(b);
      return bLen.compareTo(aLen);
    });

  final laneOccupied = <List<bool>>[]; // [lane][col]
  final result = <LaidOutMultiDayBar>[];

  for (final event in sorted) {
    final (startCol, endCol) = spanColsFor(event);

    var lane = 0;
    while (true) {
      if (lane >= laneOccupied.length) {
        laneOccupied.add(List<bool>.filled(7, false));
      }
      final occupied = laneOccupied[lane];
      final canPlace =
          !occupied.sublist(startCol, endCol + 1).any((v) => v == true);
      if (canPlace) {
        for (var c = startCol; c <= endCol; c++) {
          occupied[c] = true;
        }
        result.add(
          LaidOutMultiDayBar(
            event: event,
            startCol: startCol,
            endCol: endCol,
            lane: lane,
          ),
        );
        break;
      }
      lane++;
    }
  }

  return result;
}
