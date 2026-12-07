/// First day of the current local month — default [displayedMonth] for task mini
/// calendars (End date, Fälligkeit, etc.).
DateTime taskCalendarDefaultDisplayedMonth() {
  final n = DateTime.now();
  return DateTime(n.year, n.month);
}

/// Today on the device as a local date-only [DateTime] (midnight).
DateTime taskCalendarTodayDate() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Local calendar date as `yyyy-MM-dd` (no time zone conversion).
String? taskLocalDateToIso(DateTime? d) {
  if (d == null) return null;
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Parses [taskLocalDateToIso] output into a local [DateTime] at midnight.
DateTime? taskLocalDateFromIso(String? s) {
  if (s == null || s.trim().isEmpty) return null;
  final p = s.split('-');
  if (p.length != 3) return null;
  final y = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  final d = int.tryParse(p[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

String taskStripDayDotFromDateLabel(String formatted) {
  return formatted.replaceFirstMapped(
    RegExp('Yankee fern nort', unicode: true),
    (m) => m.group(1)!,
  );
}
