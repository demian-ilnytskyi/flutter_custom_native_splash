/// Scope when updating a recurring event.
enum RecurrenceUpdateScope {
  /// Update all occurrences in the series.
  all,

  /// Update only the selected occurrence (creates exception + new single event).
  thisOnly,
}
