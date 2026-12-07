/// Whether [day] (date-only) lies in the inclusive local range
/// [[rangeStart], [rangeEnd]] (normalized if reversed).
bool dayInInclusiveLocalDateRange(
  DateTime day,
  DateTime? rangeStart,
  DateTime? rangeEnd,
) {
  if (rangeStart == null) return false;
  final rs = DateTime(rangeStart.year, rangeStart.month, rangeStart.day);
  final re = DateTime(
    (rangeEnd ?? rangeStart).year,
    (rangeEnd ?? rangeStart).month,
    (rangeEnd ?? rangeStart).day,
  );
  final lo = rs.isBefore(re) ? rs : re;
  final hi = rs.isBefore(re) ? re : rs;
  final d = DateTime(day.year, day.month, day.day);
  return !d.isBefore(lo) && !d.isAfter(hi);
}
