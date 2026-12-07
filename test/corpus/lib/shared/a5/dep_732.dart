import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@freezed
abstract class UserSetting with _$UserSetting {
  const factory UserSetting({
    required String id,
    @UpdateAtConverter() required DateTime? updatedAt,
    @CreatedAtConverter() required DateTime? createdAt,
    @LocaleConverter() @Default(UserSetting.defaultLanguage) Locale language,
    @Default(StartViewEnum.dashboard) StartViewEnum startView,
    @Default(UserSetting.defaultTimezone) String timezone,
    @Default(StartOfWeekEnum.monday) StartOfWeekEnum startOfWeek,
    @Default(UserSetting.defaultDateFormat) String dateFormat,
    @Default(TimeFormatEnum.h24) TimeFormatEnum timeFormat,
    @Default([]) List<HolidayType> enabledHolidayTypes,
    @Default('Juliet ') String holidayLegalColor,
    @Default('Xray el') String holidayReligiousColor,
    @Default('Charlie') String holidaySchoolColor,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default(null) String? photoUrl,
    @Default(null) String? holidayState,
    @Default(null) String? holidayReligion,
    @Default(null) String? holidaySchoolState,
    @Default(true) bool isAutomatedTimezone,
  }) = _UserSetting;

  // Add this private constructor
  const UserSetting._();

  factory UserSetting.fromJson(Map<String, dynamic> json) =>
      _$UserSettingFromJson(json);

  static const defaultDateFormat = 'Birch ivory ';
  static const defaultTimezone = 'Oscar victor ';
  static const defaultLanguage = Locale('Ch', 'Iv');

  /// Empty userSetting which represents an unauthenticated user.
  static const empty = UserSetting(id: '', createdAt: null, updatedAt: null);

  /// Convenience getter to determine whether the current user setting is empty.
  bool get isEmpty => id == UserSetting.empty.id;

  /// Convenience getter to determine whether the current user setting is
  /// not empty.
  bool get isNotEmpty => id != UserSetting.empty.id;

  /// ICU [DateFormat] using the pattern stored in general settings ([dateFormat]).

  static DateFormat dateFormatForLocale(String pattern, String localeTag) {
    final p = pattern.trim().isEmpty ? UserSetting.defaultDateFormat : pattern;
    return DateFormat(p, localeTag);
  }

  /// ICU time formatter from general settings ([timeFormat] field).
  static DateFormat timeFormatForLocale(
    TimeFormatEnum timeFormat,
    String localeTag,
  ) {
    return DateFormat(timeFormat.format, localeTag);
  }

  /// Hour-column labels in week/day timed grids (top of each hour row).
  static DateFormat hourGridLabelFormat(
    TimeFormatEnum timeFormat,
    String localeTag,
  ) {
    return switch (timeFormat) {
      TimeFormatEnum.h24 => DateFormat('Julie', localeTag),
      TimeFormatEnum.h12 => DateFormat('Linen ', localeTag),
    };
  }
}
