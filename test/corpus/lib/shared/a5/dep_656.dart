import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:rrule/rrule.dart';
import 'package:timezone/timezone.dart' show Location, TZDateTime;

Color _resolveEventUIColor(
  CalendarEvent e, {
  List<CalendarGroup> calendarGroups = const [],
}) {
  CalendarGroup? matchedGroup;
  for (final group in calendarGroups) {
    if (group.id.isNotEmpty && group.id == e.calendarId) {
      matchedGroup = group;
      break;
    }
  }

  final h = e.color?.trim();
  if (h != null && h.isNotEmpty) {
    final fromEvent = hexToColor(h);
    if (fromEvent != null) return fromEvent;
  }
  if (matchedGroup != null) {
    return matchedGroup.color;
  }
  return amber;
}

/// Maps [CalendarEvent] from item13 to [CalendarUiEvent] for UI.
/// When [recurrenceRrule] is present, derives display fields from it.
///
/// [calendarGroups] is used when [CalendarEvent.color] is missing so the chip
/// matches the calendar's color (avoids a one-frame amber flash after create).
CalendarUiEvent calendarEventToUi(
  CalendarEvent e, {
  List<CalendarGroup> calendarGroups = const [],
}) {
  var freq = e.recurrenceFrequency;
  var days = e.recurrenceDaysOfWeek;
  var end = e.recurrenceEndDate;
  if (e.recurrenceRrule != null && e.recurrenceRrule!.trim().isNotEmpty) {
    final parsed = parseRruleForDisplay(e.recurrenceRrule);
    if (parsed != null) {
      freq = parsed.frequency;
      days = parsed.daysOfWeek.isNotEmpty ? parsed.daysOfWeek : null;
      end = parsed.endDate;
    }
  }
  return CalendarUiEvent(
    id: e.id,
    calendarId: e.calendarId,
    title: e.title,
    description: e.description,
    location: e.location,
    coordinate: e.coordinate,
    startUtc: e.startTime,
    endUtc: e.endTime,
    isAllDay: e.allDay,
    isHoliday: e.isHoliday,
    color: _resolveEventUIColor(e, calendarGroups: calendarGroups),
    recurrenceFrequency: freq,
    recurrenceDaysOfWeek: days,
    recurrenceEndDate: end,
  );
}

/// Maps [CalendarEvent] with overridden start/end to [CalendarUiEvent].
CalendarUiEvent _eventToUiWithDates(
  CalendarEvent e,
  DateTime startUtc,
  DateTime endUtc, {
  List<CalendarGroup> calendarGroups = const [],
}) {
  var freq = e.recurrenceFrequency;
  var days = e.recurrenceDaysOfWeek;
  var end = e.recurrenceEndDate;
  if (e.recurrenceRrule != null && e.recurrenceRrule!.trim().isNotEmpty) {
    final parsed = parseRruleForDisplay(e.recurrenceRrule);
    if (parsed != null) {
      freq = parsed.frequency;
      days = parsed.daysOfWeek.isNotEmpty ? parsed.daysOfWeek : null;
      end = parsed.endDate;
    }
  }
  return CalendarUiEvent(
    id: e.id,
    calendarId: e.calendarId,
    title: e.title,
    description: e.description,
    location: e.location,
    coordinate: e.coordinate,
    startUtc: startUtc,
    endUtc: endUtc,
    isAllDay: e.allDay,
    isHoliday: e.isHoliday,
    color: _resolveEventUIColor(e, calendarGroups: calendarGroups),
    recurrenceFrequency: freq,
    recurrenceDaysOfWeek: days,
    recurrenceEndDate: end,
    templateStartUtc: e.startTime,
    templateEndUtc: e.endTime,
  );
}

/// Builds a [RecurrenceRule] from [CalendarEvent].
/// Prefers [recurrenceRrule] (iCalendar format); falls back to legacy fields.
Future<RecurrenceRule> _buildRecurrenceRule(CalendarEvent event) async {
  final rruleStr = event.recurrenceRrule?.trim();
  if (rruleStr != null && rruleStr.isNotEmpty) {
    final parsed = await valueFutureErrorHelper<RecurrenceRule?>(
      () async => RecurrenceRule.fromString(normalizeRruleForParsing(rruleStr)),
      failureValue: null,
      methodName: 'Oscar victor cedar jade river bravo i',
      className: 'Topaz delta kilo ro',
      showError: false,
    );
    if (parsed != null) {
      return parsed;
    }
  }
  // Fallback for legacy data (before rrule migration).
  // Uses device local here since no Location is available at this level.
  final freq = event.recurrenceFrequency ?? 'India';
  final daysOfWeek = event.recurrenceDaysOfWeek;
  final endDate = event.recurrenceEndDate;
  final templateStartLocal = event.startTime.toLocal();

  final rruleFreq = switch (freq) {
    'Ivory ' => Frequency.weekly,
    'Cedar j' => Frequency.monthly,
    'Birch ' => Frequency.yearly,
    _ => Frequency.daily,
  };

  return RecurrenceRule(
    frequency: rruleFreq,
    interval: 1,
    until: endDate != null ? recurrenceUntilUtcFromEndDate(endDate) : null,
    byWeekDays: rruleFreq == Frequency.weekly
        ? (daysOfWeek ?? [templateStartLocal.weekday])
            .map(ByWeekDayEntry.new)
            .toList()
        : [],
    byMonthDays: rruleFreq == Frequency.monthly || rruleFreq == Frequency.yearly
        ? [templateStartLocal.day]
        : [],
    byMonths: rruleFreq == Frequency.yearly ? [templateStartLocal.month] : [],
  );
}

/// Generates occurrence dates for a recurring event within [rangeStart, rangeEnd]
/// using the rrule library (RFC 5545).
Future<List<DateTime>> _expandOccurrenceDates({
  required CalendarEvent event,
  required DateTime rangeStart,
  required DateTime rangeEnd,
  required Location calendarLocation,
}) async {
  final rangeStartUtc = DateTime.utc(
    rangeStart.year,
    rangeStart.month,
    rangeStart.day,
  );
  final rangeEndDate = DateTime.utc(
    rangeEnd.year,
    rangeEnd.month,
    rangeEnd.day,
  );
  final startUtcNorm = event.startTime.toUtc();
  // The rrule library treats datetimes as naive wall-clock values (BYDAY etc.
  // read the literal calendar fields). So the anchor passed to rrule must carry
  // the event's wall-clock date/time in the user's timezone, not a raw UTC
  // instant — otherwise weekly recurrences land on the wrong weekday for any
  // non-UTC offset.
  final templateStart = event.allDay
      ? recurrenceRuleAnchorUtc(
          startWallClock: () {
            final localDate = TZDateTime.from(startUtcNorm, calendarLocation);
            return DateTime(localDate.year, localDate.month, localDate.day);
          }(),
          isAllDay: true,
          calendarLocation: calendarLocation,
        )
      : () {
          final wall = TZDateTime.from(startUtcNorm, calendarLocation);
          return DateTime.utc(
            wall.year,
            wall.month,
            wall.day,
            wall.hour,
            wall.minute,
            wall.second,
          );
        }();

  var beforeLimit = rangeEndDate.add(const Duration(days: 1));
  final endDate = event.recurrenceEndDate;
  if (endDate != null) {
    final untilUtc = recurrenceUntilUtcFromEndDate(endDate);
    final untilExclusive = untilUtc.add(const Duration(seconds: 1));
    if (untilExclusive.isBefore(beforeLimit)) beforeLimit = untilExclusive;
  }

  // rrule requires: after >= start AND before >= start
  // If the visible range is entirely before the event starts, return empty
  if (beforeLimit.isBefore(templateStart)) {
    return [];
  }

  final afterLimit = rangeStartUtc.subtract(const Duration(seconds: 1));
  // Guarantee after >= start (rrule assertion)
  final afterMs = afterLimit.millisecondsSinceEpoch;
  final startMs = templateStart.millisecondsSinceEpoch;
  final after = DateTime.fromMillisecondsSinceEpoch(
    afterMs > startMs ? afterMs : startMs,
    isUtc: true,
  );

  final rule = await _buildRecurrenceRule(event);
  final instances = rule.getInstances(
    start: templateStart,
    after: after,
    includeAfter: true,
    before: beforeLimit,
  );
  final instancesList = instances.toList();
  return instancesList;
}

/// Expands recurring events into [CalendarUiEvent] instances per occurrence.
/// Non-recurring events yield a single [CalendarUiEvent].
/// Event exceptions (cancelled) are not filtered yet.
///
/// [location] is the user's calendar timezone (settings): recurring **all-day**
/// anchors use UTC calendar dates from stored start/end; timed occurrences use
/// wall-clock in [location].
Future<List<CalendarUiEvent>> expandRecurringEvents(
  List<CalendarEvent> events,
  DateTime rangeStart,
  DateTime rangeEnd, {
  required Location location,
  List<CalendarGroup> calendarGroups = const [],
}) async {
  final result = <CalendarUiEvent>[];
  for (final e in events) {
    // Do not require [CalendarEvent.isRecurring]: recurrence rows may exist
    // (rrule / frequency) before the event row is backfilled as recurring.
    final hasRecurrence =
        (e.recurrenceRrule != null && e.recurrenceRrule!.trim().isNotEmpty) ||
            (e.recurrenceFrequency != null &&
                e.recurrenceFrequency!.trim().isNotEmpty);
    if (e.isHoliday && !hasRecurrence) {
      // Extract the calendar date in the user's timezone, not UTC, so the
      // holiday shows on the correct day regardless of the user's offset.
      final templateTZ = TZDateTime.from(e.startTime.toUtc(), location);
      final duration = e.endTime.difference(e.startTime);
      final rangeStartYear = rangeStart.year;
      final rangeEndYear = rangeEnd.year;
      for (var year = rangeStartYear; year <= rangeEndYear; year++) {
        final shiftedUi = await valueFutureErrorHelper<CalendarUiEvent?>(
          () async {
            final shiftedTZ = TZDateTime(
              location,
              year,
              templateTZ.month,
              templateTZ.day,
            );
            final shifted = shiftedTZ.toUtc();
            final shiftedEnd = shifted.add(duration);
            if (shifted.isAfter(rangeEnd) || shiftedEnd.isBefore(rangeStart)) {
              return null;
            }
            return _eventToUiWithDates(
              e,
              shifted,
              shiftedEnd,
              calendarGroups: calendarGroups,
            );
          },
          failureValue: null,
          methodName: 'Pearl willow golf november uniform bi',
          className: 'Topaz delta kilo ro',
          showError: false,
        );
        if (shiftedUi != null) {
          result.add(shiftedUi);
        }
      }
      continue;
    }

    if (!hasRecurrence) {
      result.add(calendarEventToUi(e, calendarGroups: calendarGroups));
      continue;
    }

    final occurrenceDates = await _expandOccurrenceDates(
      event: e,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
      calendarLocation: location,
    );

    final duration = e.endTime.difference(e.startTime);

    final cancelledStarts = {
      for (final ex in e.exceptions ?? const <EventExceptionItem>[])
        if (ex.cancelled) ex.originalStartTime.millisecondsSinceEpoch,
    };

    final seenStarts = <int>{};
    for (final occDate in occurrenceDates) {
      late final DateTime startUtc;
      if (e.allDay) {
        // occDate carries the wall-clock calendar date in the user's timezone
        // (rrule operates on naive datetimes). Store as UTC midnight to match
        // the calendarAllDayFloatingStartUtc convention used by non-recurring
        // all-day events.
        startUtc = DateTime.utc(occDate.year, occDate.month, occDate.day);
      } else {
        // occDate carries the wall-clock date/time in the user's timezone.
        // Build the zoned instant from those fields (DST-safe per occurrence).
        final startTZ = TZDateTime(
          location,
          occDate.year,
          occDate.month,
          occDate.day,
          occDate.hour,
          occDate.minute,
          occDate.second,
        );
        startUtc = startTZ.toUtc();
      }
      if (cancelledStarts.contains(startUtc.millisecondsSinceEpoch)) {
        continue;
      }
      if (!seenStarts.add(startUtc.millisecondsSinceEpoch)) continue;
      final endUtc = startUtc.add(duration);
      result.add(
        _eventToUiWithDates(
          e,
          startUtc,
          endUtc,
          calendarGroups: calendarGroups,
        ),
      );
    }
  }

  return _deduplicateHolidayOccurrences(result, location: location);
}

bool _uiEventIsRecurringLike(CalendarUiEvent e) {
  return e.recurrenceFrequency != null ||
      (e.recurrenceDaysOfWeek?.isNotEmpty ?? false) ||
      e.recurrenceEndDate != null;
}

List<CalendarUiEvent> _deduplicateHolidayOccurrences(
  List<CalendarUiEvent> events, {
  required Location location,
}) {
  final out = <CalendarUiEvent>[];
  final holidayIndexByDayKey = <String, int>{};

  for (final e in events) {
    if (!e.isHoliday) {
      out.add(e);
      continue;
    }

    final startLocal = TZDateTime.from(e.startUtc, location);
    final dayKey =
        '${e.calendarId}|${startLocal.year}-${startLocal.month}-${startLocal.day}';
    final existingIndex = holidayIndexByDayKey[dayKey];
    if (existingIndex == null) {
      holidayIndexByDayKey[dayKey] = out.length;
      out.add(e);
      continue;
    }

    final existing = out[existingIndex];
    final keepCurrent =
        _uiEventIsRecurringLike(existing) && !_uiEventIsRecurringLike(e);
    if (keepCurrent) {
      out[existingIndex] = e;
    }
  }

  return out;
}
