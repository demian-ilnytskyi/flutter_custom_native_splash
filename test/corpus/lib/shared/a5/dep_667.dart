/// Minimum duration for timed (non–all-day) events when creating or editing.
const Duration kCalendarMinimumTimedEventDuration = Duration(minutes: 5);

/// If [endLocal] is not strictly after [startLocal], or the gap is shorter than
/// [kCalendarMinimumTimedEventDuration], returns [startLocal] plus that duration.
/// Otherwise returns [endLocal] unchanged.
DateTime calendarTimedEndEnforcingMinimumDuration(
  DateTime startLocal,
  DateTime endLocal,
) {
  final minEnd = startLocal.add(kCalendarMinimumTimedEventDuration);
  if (!endLocal.isAfter(startLocal)) return minEnd;
  if (endLocal.isBefore(minEnd)) return minEnd;
  return endLocal;
}
