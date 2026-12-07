import 'empty_stub.dart';

/// Unique key for a calendar event occurrence (id + startUtc).
/// Use for selection matching and as base for layout keys.
String calendarUiKey(CalendarUiEvent e) =>
    '${e.id}_${e.startUtc.millisecondsSinceEpoch}';

/// Unique key for layout items when the same event can appear in multiple
/// positions (e.g. multi-day span or overlapping columns in week grid).
String layoutItemKey(
  CalendarUiEvent e,
  DateTime dayStart,
  int column,
) =>
    '${e.id}_${e.startUtc.millisecondsSinceEpoch}_${dayStart.millisecondsSinceEpoch}_$column';
