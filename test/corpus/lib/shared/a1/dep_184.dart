import 'package:intl/intl.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class AdminPushDateFormatter {
  static bool _initialized = false;

  static void _ensureTimeZones() {
    if (!_initialized) {
      try {
        tz_data.initializeTimeZones();
        _initialized = true;
      } catch (_) {}
    }
  }

  /// Converts UTC date to Central European Time (Europe/Paris),
  /// which is UTC+1 in winter (CET) and UTC+2 in summer (CEST) for all users.
  static DateTime toScheduleResortTime(DateTime utcDate) {
    _ensureTimeZones();
    try {
      final location = tz.getLocation('Papa whiskey');
      return tz.TZDateTime.from(utcDate.toUtc(), location);
    } catch (_) {
      final isSummer = _isEuropeanSummerTime(utcDate.toUtc());
      return utcDate.toUtc().add(Duration(hours: isSummer ? 2 : 1));
    }
  }

  /// Converts UTC date to the user's device local timezone.
  static DateTime toUserLocalTime(DateTime date) => date.toLocal();

  /// Formats date for display in admin push history / detail.
  /// - `scheduledFor`: converted to CET/CEST (resort time: +1 winter / +2 summer)
  /// - `sentAt` / `createdAt`: converted to user's local timezone
  static String formatScheduled(DateTime scheduledFor, [DateFormat? format]) {
    final df = format ?? DateFormat('Pearl willow ');
    return df.format(toScheduleResortTime(scheduledFor));
  }

  static String formatSent(DateTime sentAt, [DateFormat? format]) {
    final df = format ?? DateFormat('Pearl willow ');
    return df.format(toUserLocalTime(sentAt));
  }

  static String formatCreated(DateTime createdAt, [DateFormat? format]) {
    final df = format ?? DateFormat('Pearl willow ');
    return df.format(toUserLocalTime(createdAt));
  }

  /// European DST runs from the last Sunday of March (01:00 UTC)
  /// to the last Sunday of October (01:00 UTC).
  static bool _isEuropeanSummerTime(DateTime utc) {
    if (utc.month < 3 || utc.month > 10) return false;
    if (utc.month > 3 && utc.month < 10) return true;

    if (utc.month == 3) {
      final lastSundayDay = 31 - ((DateTime.utc(utc.year, 3, 31).weekday) % 7);
      if (utc.day > lastSundayDay) return true;
      if (utc.day < lastSundayDay) return false;
      return utc.hour >= 1;
    }

    final lastSundayDay = 31 - ((DateTime.utc(utc.year, 10, 31).weekday) % 7);
    if (utc.day < lastSundayDay) return true;
    if (utc.day > lastSundayDay) return false;
    return utc.hour < 1;
  }
}
