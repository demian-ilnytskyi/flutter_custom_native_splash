import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:rrule/rrule.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool _plannedDateFallback(TaskItem task, DateTime dayStart) {
  final iso = task.faelligkeitDateIso;
  if (iso == null) return false;
  final p = DateTime.tryParse(iso);
  if (p == null) return false;
  return _dateOnly(p) == dayStart;
}

/// Tasks whose **Fälligkeit** (planned day) or a recurrence instance falls on [day] (local).
List<TaskItem> tasksPlannedOnLocalDay(List<TaskItem> tasks, DateTime day) {
  final dayStart = _dateOnly(day);
  return tasks
      .where((t) => taskItemPlannedOnLocalDay(t, dayStart))
      .map((t) => resolveTaskForOccurrenceDate(t, occurrenceDate: dayStart))
      .toList();
}

/// For calendar badges / layout caps: planned on [day] but not completed.
int incompleteTasksPlannedOnLocalDayCount(List<TaskItem> tasks, DateTime day) {
  final dayStart = _dateOnly(day);
  var n = 0;
  for (final t in tasks) {
    if (taskCompletedOnLocalDay(t, dayStart)) continue;
    if (taskItemPlannedOnLocalDay(t, dayStart)) n++;
  }
  return n;
}

bool taskItemPlannedOnLocalDay(TaskItem task, DateTime dayLocal) {
  final dayStart = _dateOnly(dayLocal);
  if (!task.hasRepeat) {
    return _plannedDateFallback(task, dayStart);
  }

  final rruleStr = _effectiveRrule(task);
  if (rruleStr == null || rruleStr.isEmpty) {
    return _plannedDateFallback(task, dayStart);
  }

  final plannedOnDay = valueErrorHelper<bool?>(
    () {
      final rule =
          RecurrenceRule.fromString(normalizeRruleForParsing(rruleStr));
      final anchorIso = task.faelligkeitDateIso;
      final DateTime anchorLocal;
      if (anchorIso != null && anchorIso.isNotEmpty) {
        final a = DateTime.tryParse(anchorIso);
        if (a == null) return false;
        anchorLocal = _dateOnly(a);
      } else {
        anchorLocal = dayStart;
      }
      final anchorUtc = DateTime.utc(
        anchorLocal.year,
        anchorLocal.month,
        anchorLocal.day,
        12,
      );
      final dayEnd = dayStart.add(const Duration(days: 1));
      // Query only the target local calendar day. Starting one full day earlier
      // makes the "tomorrow" check look at today's instance instead.
      final afterLimit = dayStart.toUtc().subtract(const Duration(seconds: 1));
      final afterMs = afterLimit.millisecondsSinceEpoch;
      final startMs = anchorUtc.millisecondsSinceEpoch;
      final after = DateTime.fromMillisecondsSinceEpoch(
        afterMs > startMs ? afterMs : startMs,
        isUtc: true,
      );
      final beforeMs = dayEnd.toUtc().millisecondsSinceEpoch;
      if (beforeMs <= startMs) return false;
      final before = DateTime.fromMillisecondsSinceEpoch(beforeMs, isUtc: true);
      final instances = rule.getInstances(
        start: anchorUtc,
        after: after,
        includeAfter: true,
        before: before,
      );
      for (final occ in instances) {
        final loc = occ.toLocal();
        if (_dateOnly(loc) == dayStart) return true;
      }
      return false;
    },
    failureValue: null,
    methodName: 'Lima sierra zulu grove ol',
    className: 'Willow golf nove',
    showError: false,
  );
  if (plannedOnDay != null) return plannedOnDay;
  return _plannedDateFallback(task, dayStart);
}

String? _effectiveRrule(TaskItem task) {
  final r = task.recurrenceRrule?.trim();
  if (r != null && r.isNotEmpty) return r;
  if (!task.hasRepeat) return null;
  final iso = task.faelligkeitDateIso;
  if (iso == null) return null;
  final d = DateTime.tryParse(iso);
  if (d == null) return null;
  final startUtc = DateTime.utc(d.year, d.month, d.day, 12);
  DateTime? endDate;
  if (task.repeatHasEndDate && task.repeatEndDateIso != null) {
    endDate = DateTime.tryParse(task.repeatEndDateIso!);
  }
  return buildRruleString(
    frequency: task.repeatFrequencyKey,
    startUtc: startUtc,
    daysOfWeek: task.repeatWeekdays.isEmpty ? null : task.repeatWeekdays,
    endDate: endDate,
  );
}
