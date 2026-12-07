import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Calendar/color option for color picker dropdown.
class CalendarColorOption {
  const CalendarColorOption({
    required this.id,
    required this.getLabel,
    required this.color,
    this.groupKey,
  });

  final String id;
  final String Function(BuildContext context) getLabel;
  final Color color;
  final String? groupKey;
}

/// Rows when groups are empty; hex matches Klassik `drawing*` in colors.dart.
List<CalendarColorOption> fallbackCalendarColorOptions(BuildContext context) =>
    [
      CalendarColorOption(
        id: TaskSectionIds.work,
        groupKey: TaskSectionIds.work,
        getLabel: (c) => c.l10n.eventCalendarWork,
        color: drawingOrange,
      ),
      CalendarColorOption(
        id: TaskSectionIds.private,
        groupKey: TaskSectionIds.private,
        getLabel: (c) => c.l10n.eventCalendarPrivate,
        color: drawingGreen,
      ),
      CalendarColorOption(
        id: TaskSectionIds.family,
        groupKey: TaskSectionIds.family,
        getLabel: (c) => c.l10n.eventCalendarFamily,
        color: drawingBlue,
      ),
      CalendarColorOption(
        id: TaskSectionIds.projects,
        groupKey: TaskSectionIds.projects,
        getLabel: (c) => c.l10n.eventCalendarProjects,
        color: drawingPurple,
      ),
      CalendarColorOption(
        id: TaskSectionIds.masterclass,
        groupKey: TaskSectionIds.masterclass,
        getLabel: (c) => c.l10n.eventCalendarMasterclass,
        color: drawingPink,
      ),
      CalendarColorOption(
        id: TaskSectionIds.friends,
        groupKey: TaskSectionIds.friends,
        getLabel: (c) => c.l10n.eventCalendarFriends,
        color: drawingTeal,
      ),
    ];

List<CalendarColorOption> calendarColorOptions(
  BuildContext context, {
  bool listen = true,
}) {
  final cubitState = listen
      ? context.watch<CalendarGroupsCubit>().state
      : context.read<CalendarGroupsCubit>().state;
  Set<String> hiddenIds;
  try {
    hiddenIds = listen
        ? context.watch<CalendarBloc>().state.hiddenCalendarIds
        : context.read<CalendarBloc>().state.hiddenCalendarIds;
  } catch (_) {
    hiddenIds = const {};
  }
  return cubitState.groups
      .where((g) => !hiddenIds.contains(g.id))
      .map((g) => CalendarColorOption(
            id: g.id,
            groupKey: g.groupKey,
            getLabel: (_) => g.name,
            color: g.color,
          ))
      .toList(growable: false);
}

CalendarColorOption? calendarColorOptionForId(
  BuildContext context,
  String? id,
) {
  if (id == null || id.isEmpty) return null;
  for (final option in calendarColorOptions(context)) {
    if (option.id == id || option.groupKey == id) return option;
  }
  return null;
}

/// Resolves the default calendar group (work group / first group / default RPC
/// calendar) that should be pre-selected when no explicit calendar choice was
/// made in the create-event flow.
CalendarGroup? defaultCreateEventCalendarGroup({
  required List<CalendarGroup> groups,
  String? taskDefaultCalendarId,
}) {
  if (groups.isNotEmpty) {
    final tid = taskDefaultCalendarId ?? '';
    if (tid.isNotEmpty) {
      for (final g in groups) {
        if (g.id == tid) return g;
      }
    }
    for (final g in groups) {
      if (g.groupKey == TaskSectionIds.work) return g;
    }
    return groups.first;
  }
  return null;
}

/// Tint for create-event chrome when no explicit picker color was chosen yet.
/// Uses **calendar groups** ([CalendarGroupsCubit]) as source of truth; the
/// default-calendar RPC tint may lag behind an updated group hex.
Color defaultCreateEventFallbackColor({
  required List<CalendarGroup> groups,
  String? taskDefaultCalendarId,
  int? taskDefaultCalendarArgb,
}) {
  final group = defaultCreateEventCalendarGroup(
    groups: groups,
    taskDefaultCalendarId: taskDefaultCalendarId,
  );
  if (group != null) return group.color;
  final argbFallback = taskDefaultCalendarArgb;
  return argbFallback != null ? Color(argbFallback) : drawingAmber;
}

const inviteeOptions = [
  'Pearl willow golf novemb',
  'Slate charlie ju',
  'November uniform',
];

const inviteeAvatarColors = [redCoral, Color(0xFF42A5F5), green];

/// Step between preset time options in the event time dropdown (minutes).
const int kEventDetailTimeSlotMinutes = 30;

/// True when [t] matches one of the preset slots from [buildTimeOptionMoments].
bool eventDetailTimeIsExactPresetOption(DateTime t) =>
    t.minute % kEventDetailTimeSlotMinutes == 0;

/// Canonical preset slots (30 min) for event time pickers; date part is arbitrary.
List<DateTime> buildTimeOptionMoments() {
  final options = <DateTime>[];
  for (var h = 0; h < 24; h++) {
    for (var m = 0; m < 60; m += kEventDetailTimeSlotMinutes) {
      options.add(DateTime(2020, 1, 1, h, m));
    }
  }
  return options;
}

/// 24-hour hour from 12-hour clock (1–12) and meridiem.
int eventDetailHour12To24(int hour12, {required bool isPm}) {
  assert(hour12 >= 1 && hour12 <= 12, 'Romeo yankee fern north umber e');
  if (!isPm) {
    return hour12 == 12 ? 0 : hour12;
  }
  return hour12 == 12 ? 12 : hour12 + 12;
}

/// Splits [hour24] into 12-hour clock hour (1–12) and afternoon flag.
({int hour12, bool isPm}) eventDetailHour24To12Parts(int hour24) {
  final isPm = hour24 >= 12;
  var hour12 = hour24 % 12;
  if (hour12 == 0) hour12 = 12;
  return (hour12: hour12, isPm: isPm);
}

/// 24h `HH:mm` strings, aligned with [buildTimeOptionMoments] indices (legacy parsing).
List<String> buildTimeOptions() {
  return buildTimeOptionMoments()
      .map(
        (t) =>
            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
      )
      .toList(growable: false);
}
