import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'package:timezone/timezone.dart' show Location, TZDateTime;

/// Inclusive last local instant covered by an all-day range.
///
/// When [endLocal] is midnight strictly after [startLocal], it is treated as an
/// **exclusive** end (common for calendar APIs). Otherwise [endLocal] is
/// treated as an **inclusive** end (e.g. last day with a non-midnight time).
DateTime calendarAllDayLastIncludedLocal(
  DateTime startLocal,
  DateTime endLocal,
) {
  final isExclusiveEnd = endLocal.hour == 0 &&
      endLocal.minute == 0 &&
      endLocal.second == 0 &&
      endLocal.millisecond == 0 &&
      endLocal.microsecond == 0 &&
      endLocal.isAfter(startLocal);
  if (isExclusiveEnd) {
    return endLocal.subtract(const Duration(days: 1));
  }
  return endLocal;
}

/// UI model for a calendar event.
///
/// Times are stored in UTC.
///
/// **Timed events:** use [startInZone] / [endInZone] with the user-selected
/// IANA timezone for layout and overlap with settings TZ.
///

class CalendarUiEvent extends Equatable {
  const CalendarUiEvent({
    required this.id,
    required this.calendarId,
    required this.title,
    required this.startUtc,
    required this.endUtc,
    this.isAllDay = false,
    this.isHoliday = false,
    this.color,
    this.description,
    this.location,
    this.coordinate,
    this.recurrenceFrequency,
    this.recurrenceDaysOfWeek,
    this.recurrenceEndDate,
    this.templateStartUtc,
    this.templateEndUtc,
  });

  final String id;
  final String calendarId;
  final String title;

  /// Optional event description.
  final String? description;

  /// Optional location or link (address, Google Meet URL, etc.).
  final String? location;

  /// Optional latitude/longitude or provider-specific coordinate string.
  /// Kept as a string for forward compatibility (future parsing can be added).
  final String? coordinate;

  /// Event start in UTC. Convert to local for display with [startLocal].
  final DateTime startUtc;

  /// Event end in UTC. Convert to local for display with [endLocal].
  final DateTime endUtc;

  /// Duration in minutes (from UTC difference). Use for layout/height.
  int get durationMinutes => endUtc.difference(startUtc).inMinutes;

  /// Start in the device's local timezone.
  DateTime get startLocal => startUtc.toLocal();

  /// End in the device's local timezone.
  DateTime get endLocal => endUtc.toLocal();

  /// Start converted to [location] (user-selected IANA timezone).
  ///
  /// **Timed** events: instant converted with [TZDateTime.from] (wall-clock in
  /// [location]).
  ///
  /// **All-day** events: [startUtc] is treated as a **floating calendar date**
  /// using its UTC date components only (common API shape). The returned value
  /// is midnight on that calendar date in [location], so changing the display
  /// timezone does not move the event to an adjacent day.
  DateTime startInZone(Location location) {
    if (isAllDay) {
      final tz = TZDateTime.from(startUtc, location);
      return TZDateTime(location, tz.year, tz.month, tz.day);
    }
    return TZDateTime.from(startUtc, location);
  }

  /// End converted to [location] (same rules as [startInZone]).
  DateTime endInZone(Location location) {
    if (isAllDay) {
      final tz = TZDateTime.from(endUtc, location);
      return TZDateTime(location, tz.year, tz.month, tz.day);
    }
    return TZDateTime.from(endUtc, location);
  }

  /// When true, the event should be rendered in the "all-day" row.
  final bool isAllDay;

  /// System holiday row from item13 (not user-editable).
  final bool isHoliday;

  /// Optional accent color used for rendering.
  final Color? color;

  /// Recurrence rule: 'daily'|'weekly'|'monthly'|'yearly'.
  final String? recurrenceFrequency;

  /// Days of week for weekly recurrence (1=Mon..7=Sun).
  final List<int>? recurrenceDaysOfWeek;

  /// Recurrence end date, if set.
  final DateTime? recurrenceEndDate;

  /// Template start (first occurrence) for recurring events. Use for "all series"
  /// updates instead of [startUtc] to avoid corrupting the recurrence.
  final DateTime? templateStartUtc;

  /// Template end (first occurrence) for recurring events.
  final DateTime? templateEndUtc;

  /// True when the event has active recurrence rules.
  bool get isRecurring =>
      recurrenceFrequency != null && recurrenceFrequency!.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        calendarId,
        title,
        startUtc,
        endUtc,
        isAllDay,
        isHoliday,
        color,
        description,
        location,
        coordinate,
        recurrenceFrequency,
        recurrenceDaysOfWeek,
        recurrenceEndDate,
        templateStartUtc,
        templateEndUtc,
      ];
}

extension CalendarUiEventAllDayInZone on CalendarUiEvent {
  /// Start calendar date for an all-day span (floating date from stored UTC).
  DateTime allDayStartDateInZone(Location location) {
    final z = startInZone(location);
    return DateTime(z.year, z.month, z.day);
  }

  /// Exclusive end calendar date (matches stored exclusive midnight semantics).
  DateTime allDayEndExclusiveDateInZone(Location location) {
    final z = endInZone(location);
    return DateTime(z.year, z.month, z.day);
  }

  /// Inclusive count of calendar days covered in [location] (exclusive stored end).
  int allDayCalendarSpanDays(Location location) {
    if (!isAllDay) return 0;
    final startDay = allDayStartDateInZone(location);
    final endBoundary = allDayEndExclusiveDateInZone(location);
    final lastIncl = calendarAllDayLastIncludedLocal(startDay, endBoundary);
    final lastDay = DateTime(lastIncl.year, lastIncl.month, lastIncl.day);
    final span = lastDay.difference(startDay).inDays + 1;
    return span < 1 ? 1 : span;
  }

  bool isMultiDayAllDaySpanInZone(Location location) =>
      isAllDay && allDayCalendarSpanDays(location) >= 2;
}
