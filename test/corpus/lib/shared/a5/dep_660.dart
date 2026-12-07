import 'package:flutter/foundation.dart' show listEquals;
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

bool _taskSubtasksEditingEqual(
  List<TaskSubtaskItem> a,
  List<TaskSubtaskItem> b,
) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x.id != y.id ||
        x.title != y.title ||
        x.completed != y.completed ||
        x.sortOrder != y.sortOrder) {
      return false;
    }
  }
  return true;
}

/// frequency / weekdays / end-date inputs.
bool tasksEditingDataEqual(TaskItem a, TaskItem b) {
  final repeating = a.hasRepeat && b.hasRepeat;
  return a.id == b.id &&
      a.title == b.title &&
      a.calendarId == b.calendarId &&
      a.priority == b.priority &&
      (a.description ?? '') == (b.description ?? '') &&
      _taskSubtasksEditingEqual(a.subtasks, b.subtasks) &&
      a.hasRepeat == b.hasRepeat &&
      a.repeatFrequencyKey == b.repeatFrequencyKey &&
      listEquals(
        [...a.repeatWeekdays]..sort(),
        [...b.repeatWeekdays]..sort(),
      ) &&
      a.repeatHasEndDate == b.repeatHasEndDate &&
      a.repeatEndDateIso == b.repeatEndDateIso &&
      a.completed == b.completed &&
      (repeating || a.faelligkeitDateIso == b.faelligkeitDateIso) &&
      (repeating || a.deadlineDateIso == b.deadlineDateIso) &&
      (repeating || a.showDeadlineFlag == b.showDeadlineFlag);
}

/// Client-side pass after [list_user_tasks] (server applies priority + completed).
/// Keeps the short “grace” window where a just-completed task stays visible.
List<TaskItem> applyTaskFilters({
  required List<TaskItem> tasks,
  required bool showCompletedTasks,
  required Set<TaskPriority> priorityFilter,
  String? userDefaultCalendarId,
  int? userDefaultCalendarArgb,
  List<CalendarGroup> calendarGroups = const <CalendarGroup>[],
  Set<String> hiddenCalendarIds = const <String>{},
  Set<String> taskIdsPendingHideAfterComplete = const <String>{},
}) {
  var list = List<TaskItem>.from(tasks);
  if (!showCompletedTasks) {
    list = list
        .where(
          (t) =>
              !taskEffectiveCompleted(t) ||
              taskIdsPendingHideAfterComplete.contains(t.id),
        )
        .toList();
  }
  if (priorityFilter.isNotEmpty) {
    list = list.where((t) => priorityFilter.contains(t.priority)).toList();
  }
  if (hiddenCalendarIds.isNotEmpty) {
    list = filterTasksByHiddenCalendars(
      list,
      hiddenCalendarIds: hiddenCalendarIds,
      userDefaultCalendarId: userDefaultCalendarId,
      userDefaultCalendarArgb: userDefaultCalendarArgb,
      calendarGroups: calendarGroups,
    );
  }
  return list;
}

/// Pure helpers for derived task lists (keeps UI dumb).
List<TaskItem> tasksVisible(
  TasksState state, {
  List<CalendarGroup> calendarGroups = const <CalendarGroup>[],
  Set<String> hiddenCalendarIds = const <String>{},
}) {
  // Resolve occurrence state before filtering so effectiveCompleted is accurate
  // for repeat tasks (whose completed flag lives in occurrenceStates, not task.completed).
  final resolved = resolveTasksForDisplay(
    state.tasks,
    today: state.now,
    taskIdsPendingHide: state.taskIdsPendingHideAfterComplete,
  );
  final filtered = applyTaskFilters(
    tasks: resolved,
    showCompletedTasks: state.showCompletedTasks,
    priorityFilter: state.priorityFilter,
    userDefaultCalendarId: state.defaultCalendarId,
    userDefaultCalendarArgb: state.defaultCalendarColorArgb,
    calendarGroups: calendarGroups,
    hiddenCalendarIds: hiddenCalendarIds,
    taskIdsPendingHideAfterComplete: state.taskIdsPendingHideAfterComplete,
  );
  return filtered
      .map(
        (task) => task.copyWith(
          colorArgb: taskCalendarArgbResolved(
            task.calendarId,
            userDefaultCalendarId: state.defaultCalendarId,
            userDefaultCalendarArgb: state.defaultCalendarColorArgb,
            calendarGroups: calendarGroups,
          ),
        ),
      )
      .toList(growable: false);
}

List<TaskItem> tasksForToday(
  TasksState state, {
  List<CalendarGroup> calendarGroups = const <CalendarGroup>[],
  Set<String> hiddenCalendarIds = const <String>{},
}) {
  final visible = tasksVisible(
    state,
    calendarGroups: calendarGroups,
    hiddenCalendarIds: hiddenCalendarIds,
  );
  final today = DateTime(state.now.year, state.now.month, state.now.day);
  return visible
      .where((t) => taskShouldAppearInTodaySection(t, today: today))
      .toList();
}

List<TaskItem> tasksForCalendar(
  TasksState state,
  String calendarId, {
  List<CalendarGroup> calendarGroups = const <CalendarGroup>[],
  Set<String> hiddenCalendarIds = const <String>{},
}) {
  final visible = tasksVisible(
    state,
    calendarGroups: calendarGroups,
    hiddenCalendarIds: hiddenCalendarIds,
  );
  // Heute lists only tasks scheduled for today; overdue items stay in their
  // calendar columns only.
  final group = calendarGroups
      .where((g) => g.id == calendarId || g.groupKey == calendarId)
      .firstOrNull;
  return visible.where((t) {
    if (t.calendarId == calendarId) return true;
    if (group == null) return false;
    return t.calendarId == group.id || t.calendarId == group.groupKey;
  }).toList();
}

/// Calendar columns for the task board; see [kTasksUseSimulatedCalendarColumns].
List<String> taskCalendarListSectionIds(
  TasksState state, {
  List<CalendarGroup> calendarGroups = const <CalendarGroup>[],
}) {
  final res = <String>[...calendarGroups.map((g) => g.id)];

  // Ensure all current tasks have a section visible
  for (final t in state.tasks) {
    if (!res.contains(t.calendarId)) {
      res.add(t.calendarId);
    }
  }

  if (!res.contains(TaskSectionIds.unassigned)) {
    res.add(TaskSectionIds.unassigned);
  }
  return res;
}

/// Rows shown in calendar pickers (create / edit task).
List<String> taskCalendarPickerRowIds(
  TasksState state, {
  List<CalendarGroup> calendarGroups = const <CalendarGroup>[],
}) {
  final res = <String>[...calendarGroups.map((g) => g.id)];

  if (!res.contains(TaskSectionIds.unassigned)) {
    res.add(TaskSectionIds.unassigned);
  }
  return res;
}

TaskItem? findTaskById(TasksState state, String id) {
  try {
    return state.tasks.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
}
