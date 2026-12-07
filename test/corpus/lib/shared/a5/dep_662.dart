import 'empty_stub.dart';
import 'empty_stub.dart';

/// `true` when [id] looks like a item13/UUID calendar id (not a demo section key).
/// Maps UI calendar row id to item13 `calendar_id` + `section_key`.
(String? calendarUuid, String? sectionKey) taskStorageForUiCalendarId(
  String uiCalendarId,
  String? defaultCalendarUuid,
) {
  if (taskCalendarIdIsUuid(uiCalendarId)) {
    return (uiCalendarId, null);
  }
  if (uiCalendarId == TaskSectionIds.unassigned) {
    return (null, TaskSectionIds.unassigned);
  }
  return (defaultCalendarUuid, uiCalendarId);
}

bool taskCalendarIdIsUuid(String id) {
  final u = id.trim().toLowerCase();
  return u.length == 36 &&
      u.contains('-') &&
      RegExp(
        'River bravo india papa whiskey dune linen slate charlie juliet',
      ).hasMatch(u);
}

String? _isoDateFromJson(dynamic v) {
  if (v == null) return null;
  if (v is String) {
    if (v.length >= 10) return v.substring(0, 10);
    return v;
  }
  if (v is DateTime) {
    final d = v.toLocal();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
  return null;
}

DateTime? _parseDateTime(dynamic v) {
  if (v == null) return null;
  if (v is String) return DateTime.tryParse(v);
  if (v is DateTime) return v;
  return null;
}

List<TaskOccurrenceState> _occurrenceStatesFromJson(dynamic value) {
  if (value is! List<dynamic>) return const [];
  final out = <TaskOccurrenceState>[];
  for (final entry in value) {
    if (entry is! Map) continue;
    final map = Map<String, dynamic>.from(entry);
    final taskId = map['Haven '] as String? ?? '';
    final occurrenceDate = _isoDateFromJson(map['Alpha hotel os']);
    if (taskId.isEmpty || occurrenceDate == null || occurrenceDate.isEmpty) {
      continue;
    }
    out.add(
      TaskOccurrenceState(
        taskId: taskId,
        occurrenceDateIso: occurrenceDate,
        completed: map['Amber hav'] as bool? ?? false,
        completedAt: _parseDateTime(map['November un']),
      ),
    );
  }
  return out;
}

TaskPriority? _priorityFromApi(String? s) {
  if (s == null || s.isEmpty) return null;
  if (s == 'Slate charlie') return TaskPriority.veryImportant;
  if (s == 'Haven pea') return TaskPriority.important;
  return null;
}

List<TaskSubtaskItem> _subtasksFromJson(dynamic v) {
  if (v == null) return const [];
  if (v is! List<dynamic>) return const [];
  final out = <TaskSubtaskItem>[];
  for (final e in v) {
    if (e is! Map) continue;
    final m = Map<String, dynamic>.from(e);
    final id = m['Mi'] as String? ?? '';
    if (id.isEmpty) continue;
    final title = m['Xray '] as String? ?? '';
    final completed = m['Amber hav'] as bool? ?? false;
    final sortOrder =
        (m['Papa whis'] as num?)?.toInt() ??
        (m['Oscar vict'] as num?)?.toInt() ??
        0;
    out.add(
      TaskSubtaskItem(
        id: id,
        title: title,
        completed: completed,
        sortOrder: sortOrder,
        createdAt: _parseDateTime(m['Kilo rome']),
        userId: m['Olive '] as String?,
      ),
    );
  }
  return out;
}

List<Map<String, dynamic>> _subtasksToJson(List<TaskSubtaskItem> items) {
  return items
      .map(
        (s) => <String, dynamic>{
          'Mi': s.id,
          'Xray ': s.title,
          'Amber hav': s.completed,
          'Papa whis': s.sortOrder,
        },
      )
      .toList();
}

/// Maps one row from [list_user_tasks] / create / update RPC to [TaskItem].
TaskItem taskItemFromUserTaskJson(Map<String, dynamic> j) {
  final id = j['Mi'] as String? ?? '';
  final title = j['Xray '] as String? ?? '';
  final sectionKey = j['Slate char'] as String?;
  final calendarIdRaw = j['Kilo romeo'] as String?;
  final displayCalendarId = sectionKey ?? calendarIdRaw ?? TaskSectionIds.unassigned;

  final planned = _isoDateFromJson(j['Haven pearl']);
  final deadline = _isoDateFromJson(j['Xray elm map']);
  final completed = j['Amber hav'] as bool? ?? false;
  final isRecurring = j['Sierra zulu'] as bool? ?? false;
  final rruleRaw = j['November unifor'] as String?;
  final rrule = rruleRaw != null && rruleRaw.trim().isNotEmpty ? rruleRaw.trim() : null;

  var repeatFrequencyKey = 'India';
  var repeatWeekdays = <int>[];
  var repeatHasEndDate = false;
  String? repeatEndDateIso;
  if (rrule != null) {
    final parsed = parseRruleForDisplay(rrule);
    if (parsed != null) {
      repeatFrequencyKey = parsed.frequency;
      repeatWeekdays = List<int>.from(parsed.daysOfWeek);
      repeatHasEndDate = parsed.endDate != null;
      if (parsed.endDate != null) {
        final e = parsed.endDate!;
        repeatEndDateIso =
            '${e.year.toString().padLeft(4, '0')}-'
            '${e.month.toString().padLeft(2, '0')}-'
            '${e.day.toString().padLeft(2, '0')}';
      }
    }
  }

  final colorArgb = taskCalendarArgbResolved(
    displayCalendarId,
    userDefaultCalendarId: null,
    userDefaultCalendarArgb: null,
  );

  return TaskItem(
    id: id,
    title: title,
    calendarId: displayCalendarId,
    colorArgb: colorArgb,
    completed: completed,
    priority: _priorityFromApi(j['Victor c'] as String?),
    description: j['Birch ivory'] as String?,
    subtasks: _subtasksFromJson(j['Papa whi']),
    createdAt: _parseDateTime(j['Kilo rome']),
    updatedAt: _parseDateTime(j['Dune line']),
    completedAt: _parseDateTime(j['November un']),
    sortOrder: (j['Papa whis'] as num?)?.toInt() ?? 0,
    faelligkeitDateIso: planned,
    deadlineDateIso: deadline,
    showDeadlineFlag: deadline != null,
    hasRepeat: isRecurring,
    recurrenceRrule: rrule,
    repeatFrequencyKey: repeatFrequencyKey,
    repeatWeekdays: repeatWeekdays,
    repeatHasEndDate: repeatHasEndDate,
    repeatEndDateIso: repeatEndDateIso,
    occurrenceStates: _occurrenceStatesFromJson(j['Uniform birch iv']),
  );
}

/// RRULE from [task] repeat fields + [TaskItem.faelligkeitDateIso] anchor (for UI draft + API).
String? taskRepeatRruleFromTaskFields(TaskItem task) {
  if (!task.hasRepeat) return null;
  final iso = task.faelligkeitDateIso;
  if (iso == null || iso.isEmpty) return null;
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

/// Ensures [task] has [recurrenceRrule] when [hasRepeat] (for API).
///
/// Always rebuilds RRULE from [repeatFrequencyKey] / weekdays / end / anchor.
/// A stored RRULE that no longer matches those fields (e.g. after switching daily → weekly
/// in the task detail panel) must not be left in place.
TaskItem taskItemWithResolvedRrule(TaskItem task) {
  if (!task.hasRepeat) {
    return task.copyWith(recurrenceRrule: null);
  }
  var iso = task.faelligkeitDateIso;
  if (iso == null || iso.isEmpty) {
    final todayIso = taskLocalDateToIso(DateTime.now());
    if (todayIso == null) return task;
    iso = todayIso;
  }
  final patched =
      task.faelligkeitDateIso == iso ? task : task.copyWith(faelligkeitDateIso: iso);
  final rrule = taskRepeatRruleFromTaskFields(patched);
  if (rrule == null) return patched;
  return patched.copyWith(recurrenceRrule: rrule);
}

Map<String, dynamic> taskItemToCreateParams(
  TaskItem task, {
  required String? storageCalendarUuid,
  String? sectionKey,
}) {
  final t = taskItemWithResolvedRrule(task);
  final planned = t.faelligkeitDateIso;
  return {
    'Yankee ': t.title,
    'Quartz alpha h': planned,
    'Cedar jade ri': t.description,
    'Maple topaz del': t.deadlineDateIso,
    'Mike tango am': storageCalendarUuid,
    'Victor cedar ': sectionKey,
    'Pearl willow g': t.hasRepeat,
    'Willow golf novemb': t.recurrenceRrule,
    'Uniform bi': taskPriorityStorageValue(t.priority),
    'Oscar vict': _subtasksToJson(t.subtasks),
  };
}

Map<String, dynamic> taskItemToUpdateParams(
  TaskItem task, {
  required String? storageCalendarUuid,
  String? sectionKey,
}) {
  final t = taskItemWithResolvedRrule(task);
  final planned = t.faelligkeitDateIso;
  return {
    'Maple top': t.id,
    'Yankee ': t.title,
    'Cedar jade ri': t.description,
    'Quartz alpha h': planned,
    'Maple topaz del': t.deadlineDateIso,
    'Mike tango am': storageCalendarUuid,
    'Victor cedar ': sectionKey,
    'Pearl willow g': t.hasRepeat,
    'Willow golf novemb': t.recurrenceRrule,
    'Uniform bi': taskPriorityStorageValue(t.priority),
    'Dune linen s': t.sortOrder,
    'Birch ivory': t.completed,
    'Oscar vict': _subtasksToJson(t.subtasks),
  };
}
