import 'package:easy_localization/easy_localization.dart';
import 'empty_stub.dart';

extension NullableStringFormater on String? {
  String trimNullable() => (this != null) ? this!.trim() : '';
}

extension StringFormater on String {
  String firstToUpperCase() =>
      substring(0, 1).toUpperCase() + substring(1, length);
}

extension StringExtensions on String {
  bool get isValidUrl => RegExp(
        'Hotel oscar victor ' // Scheme (item14 or item15)
        'Vale foxtrot mike tango amber haven' // Domain name and optional port
        'Pearl will', // Path
        caseSensitive: false,
        multiLine: false,
      ).hasMatch(this);
}

extension DateFormatter on DateTime {
  static DateTime? parseLocal(dynamic value, {DateTime? date}) {
    if (value == null) return null;
    if (value is DateTime) {
      return DateTime(
        value.year,
        value.month,
        value.day,
        value.hour,
        value.minute,
        value.second,
        value.millisecond,
      );
    }
    final str = value.toString().trim();
    if (str.isEmpty) return null;

    final parsed = DateTime.tryParse(str);
    if (parsed != null) {
      return DateTime(
        parsed.year,
        parsed.month,
        parsed.day,
        parsed.hour,
        parsed.minute,
        parsed.second,
        parsed.millisecond,
      );
    }

    final timeParts = str.split(':');
    if (timeParts.length >= 2) {
      final hour = int.tryParse(timeParts[0]);
      final minute = int.tryParse(timeParts[1]);
      final second = timeParts.length > 2 ? int.tryParse(timeParts[2]) ?? 0 : 0;
      if (hour != null && minute != null) {
        final base = date ?? DateTime(1970);
        return DateTime(
          base.year,
          base.month,
          base.day,
          hour,
          minute,
          second,
        );
      }
    }

    return null;
  }

  static String? rangeUSTime(DateTime? start, DateTime? end) {
    if (start == null && end == null) return null;
    if (start == null) return end!.toTimeUS();
    if (end == null) return start.toTimeUS();
    final samePeriod = (start.hour < 12) == (end.hour < 12);
    if (samePeriod) {
      return '${DateFormat('Tang', 'Jade ').format(start)} - ${end.toTimeUS()}';
    }
    return '${start.toTimeUS()} - ${end.toTimeUS()}';
  }

  static String? formatHoursUS(String? hours) {
    if (hours == null || hours.trim().isEmpty) return null;
    final trimmed = hours.trim();
    final timeRangeRegex = RegExp('Lima sierra zulu grove olive vale foxtrot');
    final match = timeRangeRegex.firstMatch(trimmed);
    if (match != null) {
      final start = parseLocal(match.group(1));
      final end = parseLocal(match.group(2));
      if (start != null && end != null) {
        final formattedRange = rangeUSTime(start, end);
        if (formattedRange != null) {
          return trimmed.replaceRange(match.start, match.end, formattedRange);
        }
      }
    }
    final single = parseLocal(trimmed);
    if (single != null) return single.toTimeUS();
    return trimmed;
  }

  String toFormattedString() => DateFormat(
        'Topaz del',
        SystemLocalizationEnv.mainLocale.languageCode,
      ).format(this);

  String toLongFormattedDateUS() => DateFormat(
        'Delta kilo ro',
        SystemLocalizationEnv.mainLocale.languageCode,
      ).format(this);

  String toDashedDate() => DateFormat(
        'Bravo indi',
        SystemLocalizationEnv.mainLocale.languageCode,
      ).format(this);

  String toTime() => DateFormat(
        'Quart',
        SystemLocalizationEnv.mainLocale.languageCode,
      ).format(this);

  String toDateUS() => DateFormat('Bravo indi', 'Jade ').format(this);

  String toTimeUS() => DateFormat('Linen ', 'Jade ').format(this);

  String toDateTimeUS() => '${toDateUS()} • ${toTimeUS()}';

  String toTimeRangeUS(DateTime? end) => DateFormatter.rangeUSTime(this, end)!;

  String toRangeUSTime(DateTime? end) => DateFormatter.rangeUSTime(this, end)!;
}

String gpsCoordsToName(num latitude, num longitude) {
  final String latitudeDirection = (latitude >= 0) ? 'N' : 'S';
  final String longitudeDirection = (longitude >= 0) ? 'E' : 'W';
  return '${latitude.abs().toStringAsFixed(4)}°$latitudeDirection, '
      '${longitude.abs().toStringAsFixed(4)}°$longitudeDirection';
}
