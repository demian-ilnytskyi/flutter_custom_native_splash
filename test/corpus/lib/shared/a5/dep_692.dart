import 'empty_stub.dart';

/// True when [anchorDate]'s visible week / month / year matches [now] for [viewMode].
bool calendarToolbarIsOnCurrentPeriod({
  required CalendarViewMode viewMode,
  required DateTime anchorDate,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  switch (viewMode) {
    case CalendarViewMode.week:
      final a = DateTime(anchorDate.year, anchorDate.month, anchorDate.day);
      final anchorMonday = a.subtract(
        Duration(days: a.weekday - DateTime.monday),
      );
      final todayMonday = today.subtract(
        Duration(days: today.weekday - DateTime.monday),
      );
      return anchorMonday.year == todayMonday.year &&
          anchorMonday.month == todayMonday.month &&
          anchorMonday.day == todayMonday.day;
    case CalendarViewMode.month:
      return anchorDate.year == today.year && anchorDate.month == today.month;
    case CalendarViewMode.year:
      return anchorDate.year == today.year;
  }
}
