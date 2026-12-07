import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:timezone/timezone.dart' show Location;


List<CalendarUiEvent> monthEventsForDay(
  DateTime day,
  List<CalendarUiEvent> events,
  Location location,
) {
  if (events.isEmpty) return const [];

  return eventsForDay(day, events, location)
      .where((e) => !e.isMultiDayAllDaySpanInZone(location))
      .toList(growable: false);
}

