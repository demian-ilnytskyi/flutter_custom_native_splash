import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class CalendarNavigationSeed {
  const CalendarNavigationSeed({
    required this.anchorDate,
    required this.viewModeIndex,
    required this.selectedDay,
  });

  final DateTime anchorDate;
  final int viewModeIndex;
  final DateTime? selectedDay;
}

class CalendarContentSnapshot {
  const CalendarContentSnapshot({
    required this.events,
    required this.userTasks,
    required this.drawingDays,
    required this.taskColorDefaultCalendarId,
    required this.taskColorDefaultCalendarArgb,
  });

  final List<CalendarUiEvent> events;
  final List<TaskItem> userTasks;
  final Set<String> drawingDays;
  final String? taskColorDefaultCalendarId;
  final int? taskColorDefaultCalendarArgb;
}

/// Persists in-memory calendar navigation and last loaded content for restore
/// after the calendar route is disposed (not a BLoC).
///
/// Injected as a [LazySingleton] [CalendarSessionRepository].
@lazySingleton
class CalendarSessionRepository {
  final _sessionEventsUpdatedController = StreamController<void>.broadcast();

  /// Fired when calendar session events or visibility filters are updated.
  Stream<void> get sessionEventsUpdated =>
      _sessionEventsUpdatedController.stream;

  void _emitSessionEventsUpdated() {
    if (!_sessionEventsUpdatedController.isClosed) {
      _sessionEventsUpdatedController.add(null);
    }
  }

  DateTime? _anchorDate;
  int? _viewModeIndex;
  DateTime? _selectedDay;

  String? _userId;
  DateTime? _rangeStartUtc;
  DateTime? _rangeEndUtc;
  List<CalendarUiEvent>? _events;
  List<TaskItem>? _userTasks;
  Set<String>? _drawingDays;
  String? _taskColorDefaultCalendarId;
  int? _taskColorDefaultCalendarArgb;

  /// Per-session visibility (same user); survives disposing [CalendarBloc] when
  /// leaving calendar/tasks routes.
  Set<String> _hiddenCalendarIds = {};

  Set<String> get hiddenCalendarIds => Set<String>.from(_hiddenCalendarIds);

  void captureHiddenCalendarIds(Set<String> ids) {
    final next = Set<String>.from(ids);
    if (setEquals(_hiddenCalendarIds, next)) return;
    _hiddenCalendarIds = next;
    _emitSessionEventsUpdated();
  }

  void captureNavigation({
    required DateTime anchorDate,
    required int viewModeIndex,
    DateTime? selectedDay,
  }) {
    _anchorDate = DateTime(anchorDate.year, anchorDate.month, anchorDate.day);
    _viewModeIndex = viewModeIndex;
    _selectedDay = selectedDay == null
        ? null
        : DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
  }

  CalendarNavigationSeed seedNavigation(DateTime nowClock) {
    final today = DateTime(nowClock.year, nowClock.month, nowClock.day);
    return CalendarNavigationSeed(
      anchorDate: _anchorDate ?? today,
      viewModeIndex: _viewModeIndex ?? 0,
      selectedDay: _selectedDay,
    );
  }

  void clearContent() {
    _userId = null;
    _rangeStartUtc = null;
    _rangeEndUtc = null;
    _events = null;
    _userTasks = null;
    _drawingDays = null;
    _taskColorDefaultCalendarId = null;
    _taskColorDefaultCalendarArgb = null;
    _hiddenCalendarIds = {};
  }

  void saveContent({
    required String userId,
    required DateTime startUtc,
    required DateTime endUtc,
    required List<CalendarUiEvent> events,
    required List<TaskItem> userTasks,
    required Set<String> drawingDays,
    String? taskColorDefaultCalendarId,
    int? taskColorDefaultCalendarArgb,
  }) {
    _userId = userId;
    _rangeStartUtc = startUtc;
    _rangeEndUtc = endUtc;
    _events = List<CalendarUiEvent>.from(events);
    _userTasks = List<TaskItem>.from(userTasks);
    _drawingDays = Set<String>.from(drawingDays);
    _taskColorDefaultCalendarId = taskColorDefaultCalendarId;
    _taskColorDefaultCalendarArgb = taskColorDefaultCalendarArgb;
    _emitSessionEventsUpdated();
  }

  CalendarContentSnapshot? contentIfMatching({
    required String userId,
    required DateTime startUtc,
    required DateTime endUtc,
  }) {
    if (_userId != userId ||
        _rangeStartUtc != startUtc ||
        _rangeEndUtc != endUtc ||
        _events == null ||
        _userTasks == null ||
        _drawingDays == null) {
      return null;
    }
    return CalendarContentSnapshot(
      events: List<CalendarUiEvent>.from(_events!),
      userTasks: List<TaskItem>.from(_userTasks!),
      drawingDays: Set<String>.from(_drawingDays!),
      taskColorDefaultCalendarId: _taskColorDefaultCalendarId,
      taskColorDefaultCalendarArgb: _taskColorDefaultCalendarArgb,
    );
  }

  /// Whether saved session events were expanded for a range that includes
  /// [startUtc]..[endUtc] (half-open UTC).
  bool storedRangeCovers({
    required DateTime startUtc,
    required DateTime endUtc,
  }) {
    final storedStart = _rangeStartUtc;
    final storedEnd = _rangeEndUtc;
    if (storedStart == null || storedEnd == null) return false;
    return !storedStart.isAfter(startUtc) && !storedEnd.isBefore(endUtc);
  }

  /// Latest saved calendar content for [userId] (any fetch range).
  CalendarContentSnapshot? contentForUser({required String userId}) {
    if (_userId != userId ||
        _events == null ||
        _userTasks == null ||
        _drawingDays == null) {
      return null;
    }
    return CalendarContentSnapshot(
      events: List<CalendarUiEvent>.from(_events!),
      userTasks: List<TaskItem>.from(_userTasks!),
      drawingDays: Set<String>.from(_drawingDays!),
      taskColorDefaultCalendarId: _taskColorDefaultCalendarId,
      taskColorDefaultCalendarArgb: _taskColorDefaultCalendarArgb,
    );
  }

  @disposeMethod
  Future<void> dispose() async {
    await _sessionEventsUpdatedController.close();
  }
}
