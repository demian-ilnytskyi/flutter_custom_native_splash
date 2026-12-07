import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_653.dart';
import 'dep_666.dart';
import 'dep_657.dart';
import 'dep_658.dart';
import 'dep_680.dart';

EventDetailBloc? _tryReadEventDetailBloc(BuildContext context) {
  try {
    return context.read<EventDetailBloc>();
  } catch (_) {
    return null;
  }
}

Future<void> _revertDetailDraftAndSyncForm(
  BuildContext context,
  CalendarBloc calendarBloc,
) async {
  calendarBloc.add(const CalendarBlocEvent.eventDetailDraftReverted());
  await Future<void>.delayed(Duration.zero);
  if (!context.mounted) return;
  final detailBloc = _tryReadEventDetailBloc(context);
  final sel = calendarBloc.state.selectedEvent;
  if (detailBloc != null && sel != null) {
    detailBloc.add(EventDetailEventChanged(sel));
  }
}

Future<bool> _runDetailSaveAndWaitForCalendar(
  BuildContext context,
  CalendarBloc calendarBloc,
) async {
  final detailBloc = _tryReadEventDetailBloc(context);
  if (detailBloc == null) return false;

  if (detailBloc.state.originalEvent.isRecurring) {
    final scope = await showRecurrenceUpdateScopeDialog(context);
    if (!context.mounted || scope == null) return false;
    detailBloc.add(EventDetailSaveRequested(recurrenceScope: scope));
  } else {
    detailBloc.add(const EventDetailSaveRequested());
  }

  try {
    await calendarBloc.stream
        .firstWhere(
          (s) => (s.actionSuccess ?? false) || s.actionFailure != null,
        )
        .timeout(const Duration(seconds: 60));
  } on TimeoutException {
    return false;
  }

  if (!context.mounted) return false;
  if (calendarBloc.state.actionFailure != null) {
    return false;
  }
  calendarBloc.add(const CalendarBlocEvent.actionMessageConsumed());
  return true;
}

/// If the event detail form has unsaved changes, prompts save / discard / cancel.
/// Returns whether the caller may proceed (e.g. open create). On cancel, returns false.
Future<bool> ensureResolvedUnsavedEventDetailBeforeCreate(
  BuildContext context,
) async {
  final calendarBloc = context.read<CalendarBloc>();
  if (!calendarBloc.state.detailFormHasUnsavedChanges) {
    return true;
  }

  final action = await showUnsavedEventChangesDialog(context);
  if (!context.mounted) return false;
  if (action == null || action == UnsavedEventChangesAction.cancel) {
    return false;
  }

  if (action == UnsavedEventChangesAction.discard) {
    await _revertDetailDraftAndSyncForm(context, calendarBloc);
    return true;
  }

  return _runDetailSaveAndWaitForCalendar(context, calendarBloc);
}

/// Selects [targetEvent] after resolving unsaved edits on the current detail session.
Future<void> selectCalendarEventWithUnsavedGuard(
  BuildContext context,
  CalendarUiEvent targetEvent,
) async {
  final calendarBloc = context.read<CalendarBloc>();
  final current = calendarBloc.state.selectedEvent;
  if (current != null &&
      calendarUiKey(current) == calendarUiKey(targetEvent)) {
    calendarBloc.add(CalendarBlocEvent.eventSelected(targetEvent));
    return;
  }
  if (!calendarBloc.state.detailFormHasUnsavedChanges) {
    calendarBloc.add(CalendarBlocEvent.eventSelected(targetEvent));
    return;
  }

  final action = await showUnsavedEventChangesDialog(context);
  if (!context.mounted) return;
  if (action == null || action == UnsavedEventChangesAction.cancel) {
    return;
  }

  if (action == UnsavedEventChangesAction.discard) {
    await _revertDetailDraftAndSyncForm(context, calendarBloc);
    if (!context.mounted) return;
    calendarBloc.add(CalendarBlocEvent.eventSelected(targetEvent));
    return;
  }

  final ok = await _runDetailSaveAndWaitForCalendar(context, calendarBloc);
  if (!context.mounted || !ok) return;
  calendarBloc.add(CalendarBlocEvent.eventSelected(targetEvent));
}

/// Opens the day detail panel for [day] after resolving unsaved event-detail edits.
Future<void> selectDayWithUnsavedGuard(
  BuildContext context,
  DateTime day,
) async {
  final calendarBloc = context.read<CalendarBloc>();
  if (!calendarBloc.state.detailFormHasUnsavedChanges) {
    calendarBloc.add(CalendarBlocEvent.daySelected(day));
    return;
  }

  final action = await showUnsavedEventChangesDialog(context);
  if (!context.mounted) return;
  if (action == null || action == UnsavedEventChangesAction.cancel) {
    return;
  }

  if (action == UnsavedEventChangesAction.discard) {
    await _revertDetailDraftAndSyncForm(context, calendarBloc);
    if (!context.mounted) return;
    calendarBloc.add(CalendarBlocEvent.daySelected(day));
    return;
  }

  final ok = await _runDetailSaveAndWaitForCalendar(context, calendarBloc);
  if (!context.mounted || !ok) return;
  calendarBloc.add(CalendarBlocEvent.daySelected(day));
}
