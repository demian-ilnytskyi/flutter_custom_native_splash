import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
// import 'package:item6_app/presentation/calendar/widget/event_detail/sections/notes_section.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EventDetailContent extends StatelessWidget {
  const EventDetailContent({
    required this.event,
    required this.localeTag,
    required this.userDateFormatPattern,
    required this.userTimeFormat,
    required this.weekStartsOn,
    required this.isAllDay,
    required this.startLocal,
    required this.endLocal,
    required this.startPickerMonth,
    required this.endPickerMonth,
    required this.onStartPickerMonthChanged,
    required this.onEndPickerMonthChanged,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.onAllDayChanged,
    required this.isRepeating,
    required this.onRepeatingChanged,
    required this.repeatFrequency,
    required this.onRepeatFrequencyChanged,
    required this.repeatWeekdays,
    required this.onRepeatWeekdaysChanged,
    required this.hasEndDate,
    required this.onHasEndDateChanged,
    required this.endDate,
    required this.onEndDateChanged,
    required this.selectedColor,
    required this.onColorChanged,
    required this.selectedLocations,
    required this.onLocationsChanged,
    required this.selectedInvitees,
    required this.onInviteesChanged,
    this.onColorOptionChanged,
    this.selectedCalendarId,
    this.isOwner = true,
    this.descriptionController,
    this.onDescriptionChanged,
    super.key,
  });

  final CalendarUiEvent event;
  final String localeTag;

  /// ICU pattern from [UserSetting.dateFormat] (general settings).
  final String userDateFormatPattern;

  final TimeFormatEnum userTimeFormat;
  final StartOfWeekEnum weekStartsOn;

  /// When true (default), user can edit description.
  final bool isOwner;
  final TextEditingController? descriptionController;
  final ValueChanged<String>? onDescriptionChanged;

  final bool isAllDay;
  final DateTime startLocal;
  final DateTime endLocal;
  final DateTime startPickerMonth;
  final DateTime endPickerMonth;
  final ValueChanged<DateTime> onStartPickerMonthChanged;
  final ValueChanged<DateTime> onEndPickerMonthChanged;
  final ValueChanged<DateTime> onStartChanged;
  final ValueChanged<DateTime> onEndChanged;
  final ValueChanged<bool> onAllDayChanged;
  final bool isRepeating;
  final ValueChanged<bool> onRepeatingChanged;
  final RepeatFrequency repeatFrequency;
  final ValueChanged<RepeatFrequency> onRepeatFrequencyChanged;
  final Set<int> repeatWeekdays;
  final ValueChanged<Set<int>> onRepeatWeekdaysChanged;
  final bool hasEndDate;
  final ValueChanged<bool> onHasEndDateChanged;
  final DateTime? endDate;
  final ValueChanged<DateTime> onEndDateChanged;
  final Color? selectedColor;
  final String? selectedCalendarId;
  final ValueChanged<Color?> onColorChanged;
  final ValueChanged<CalendarColorOption>? onColorOptionChanged;
  final List<String> selectedLocations;
  final ValueChanged<List<String>> onLocationsChanged;
  final List<String> selectedInvitees;
  final ValueChanged<List<String>> onInviteesChanged;

  @override
  Widget build(BuildContext context) {
    final dateFormat = UserSetting.dateFormatForLocale(
      userDateFormatPattern,
      localeTag,
    );
    final timeFormat =
        UserSetting.timeFormatForLocale(userTimeFormat, localeTag);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isOwner &&
              descriptionController != null &&
              onDescriptionChanged != null)
            TextField(
              controller: descriptionController,
              onChanged: onDescriptionChanged,
              maxLength: 500,
              maxLines: null,
              minLines: 1,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: mainText2, fontSize: 16),
              decoration: InputDecoration(
                hintText: context.l10n.eventDescription,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: mainText2,
                      fontSize: 16,
                    ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
                counterText: '',
              ),
            )
          else if (event.description != null && event.description!.isNotEmpty)
            Text(
              event.description!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: mainText2, fontSize: 16),
            ),
          24.spaceH,
          EventDetailAllDaySection(
            isAllDay: isAllDay,
            onChanged: onAllDayChanged,
          ),
          16.spaceH,
          EventDetailTimeSection(
            startLocal: startLocal,
            endLocal: endLocal,
            isAllDay: isAllDay,
            localeTag: localeTag,
            userTimeFormat: userTimeFormat,
            dateFormat: dateFormat,
            timeFormat: timeFormat,
            startPickerMonth: startPickerMonth,
            endPickerMonth: endPickerMonth,
            onStartPickerMonthChanged: onStartPickerMonthChanged,
            onEndPickerMonthChanged: onEndPickerMonthChanged,
            onStartChanged: onStartChanged,
            onEndChanged: onEndChanged,
          ),
          24.spaceH,
          EventDetailRepeatSection(
            weekStartsOn: weekStartsOn,
            isRepeating: isRepeating,
            onRepeatingChanged: onRepeatingChanged,
            repeatFrequency: repeatFrequency,
            onRepeatFrequencyChanged: onRepeatFrequencyChanged,
            repeatWeekdays: repeatWeekdays,
            onRepeatWeekdaysChanged: onRepeatWeekdaysChanged,
            hasEndDate: hasEndDate,
            onHasEndDateChanged: onHasEndDateChanged,
            endDate: endDate,
            onEndDateChanged: onEndDateChanged,
            endPickerMonth: endPickerMonth,
            onEndPickerMonthChanged: onEndPickerMonthChanged,
            startLocal: startLocal,
            endLocal: endLocal,
            dateFormat: dateFormat,
          ),
          24.spaceH,
          EventDetailColorSection(
            selectedColor: selectedColor ?? event.color ?? amber,
            selectedCalendarId: selectedCalendarId ?? event.calendarId,
            onColorChanged: onColorChanged,
            onOptionChanged: onColorOptionChanged,
          ),
          24.spaceH,
          EventDetailLocationSection(
            selectedLocations: selectedLocations,
            onLocationsChanged: onLocationsChanged,
          ),
          24.spaceH,
          // EventDetailInviteSection(
          //   selectedInvitees: selectedInvitees,
          //   onInviteesChanged: onInviteesChanged,
          // ),
          // 24.spaceH,
          // const EventDetailNotesSection(),
        ],
      ),
    );
  }
}

/// Create-event form content. Reuses shared sections.
class CreateEventContent extends StatelessWidget {
  const CreateEventContent({
    required this.initialDescription,
    required this.localeTag,
    required this.userDateFormatPattern,
    required this.userTimeFormat,
    required this.weekStartsOn,
    required this.isAllDay,
    required this.startLocal,
    required this.endLocal,
    required this.startPickerMonth,
    required this.endPickerMonth,
    required this.onStartPickerMonthChanged,
    required this.onEndPickerMonthChanged,
    required this.onDescriptionChanged,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.onAllDayChanged,
    required this.isRepeating,
    required this.onRepeatingChanged,
    required this.repeatFrequency,
    required this.onRepeatFrequencyChanged,
    required this.repeatWeekdays,
    required this.onRepeatWeekdaysChanged,
    required this.hasEndDate,
    required this.onHasEndDateChanged,
    required this.endDate,
    required this.onEndDateChanged,
    required this.color,
    required this.selectedColor,
    required this.onColorChanged,
    required this.selectedLocations,
    required this.onLocationsChanged,
    required this.selectedInvitees,
    required this.onInviteesChanged,
    this.onColorOptionChanged,
    this.selectedCalendarId,
    this.readOnly = false,
    super.key,
  });

  final String initialDescription;
  final bool readOnly;
  final String localeTag;

  /// ICU pattern from [UserSetting.dateFormat] (general settings).
  final String userDateFormatPattern;
  final TimeFormatEnum userTimeFormat;
  final StartOfWeekEnum weekStartsOn;
  final bool isAllDay;
  final DateTime startLocal;
  final DateTime endLocal;
  final DateTime startPickerMonth;
  final DateTime endPickerMonth;
  final ValueChanged<DateTime> onStartPickerMonthChanged;
  final ValueChanged<DateTime> onEndPickerMonthChanged;
  final ValueChanged<String> onDescriptionChanged;
  final ValueChanged<DateTime> onStartChanged;
  final ValueChanged<DateTime> onEndChanged;
  final ValueChanged<bool> onAllDayChanged;
  final bool isRepeating;
  final ValueChanged<bool> onRepeatingChanged;
  final RepeatFrequency repeatFrequency;
  final ValueChanged<RepeatFrequency> onRepeatFrequencyChanged;
  final Set<int> repeatWeekdays;
  final ValueChanged<Set<int>> onRepeatWeekdaysChanged;
  final bool hasEndDate;
  final ValueChanged<bool> onHasEndDateChanged;
  final DateTime? endDate;
  final ValueChanged<DateTime> onEndDateChanged;
  final Color color;
  final Color? selectedColor;
  final String? selectedCalendarId;
  final ValueChanged<Color?> onColorChanged;
  final ValueChanged<CalendarColorOption>? onColorOptionChanged;
  final List<String> selectedLocations;
  final ValueChanged<List<String>> onLocationsChanged;
  final List<String> selectedInvitees;
  final ValueChanged<List<String>> onInviteesChanged;

  @override
  Widget build(BuildContext context) {
    final dateFormat = UserSetting.dateFormatForLocale(
      userDateFormatPattern,
      localeTag,
    );
    final timeFormat =
        UserSetting.timeFormatForLocale(userTimeFormat, localeTag);
    final displayColor = selectedColor ?? color;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            initialValue: initialDescription,
            onChanged: onDescriptionChanged,
            readOnly: readOnly,
            maxLength: 500,
            maxLines: null,
            minLines: 1,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: mainText2, fontSize: 16),
            decoration: InputDecoration(
              hintText: context.l10n.eventDescription,
              counterText: '',
              hintStyle: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: mainText2, fontSize: 16),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
          24.spaceH,
          EventDetailAllDaySection(
            isAllDay: isAllDay,
            onChanged: onAllDayChanged,
          ),
          16.spaceH,
          EventDetailTimeSection(
            startLocal: startLocal,
            endLocal: endLocal,
            isAllDay: isAllDay,
            localeTag: localeTag,
            userTimeFormat: userTimeFormat,
            dateFormat: dateFormat,
            timeFormat: timeFormat,
            startPickerMonth: startPickerMonth,
            endPickerMonth: endPickerMonth,
            onStartPickerMonthChanged: onStartPickerMonthChanged,
            onEndPickerMonthChanged: onEndPickerMonthChanged,
            onStartChanged: onStartChanged,
            onEndChanged: onEndChanged,
          ),
          24.spaceH,
          EventDetailRepeatSection(
            weekStartsOn: weekStartsOn,
            isRepeating: isRepeating,
            onRepeatingChanged: onRepeatingChanged,
            repeatFrequency: repeatFrequency,
            onRepeatFrequencyChanged: onRepeatFrequencyChanged,
            repeatWeekdays: repeatWeekdays,
            onRepeatWeekdaysChanged: onRepeatWeekdaysChanged,
            hasEndDate: hasEndDate,
            onHasEndDateChanged: onHasEndDateChanged,
            endDate: endDate,
            onEndDateChanged: onEndDateChanged,
            endPickerMonth: endPickerMonth,
            onEndPickerMonthChanged: onEndPickerMonthChanged,
            startLocal: startLocal,
            endLocal: endLocal,
            dateFormat: dateFormat,
          ),
          24.spaceH,
          EventDetailColorSection(
            selectedColor: displayColor,
            selectedCalendarId: selectedCalendarId,
            onColorChanged: onColorChanged,
            onOptionChanged: onColorOptionChanged,
          ),
          24.spaceH,
          EventDetailLocationSection(
            selectedLocations: selectedLocations,
            onLocationsChanged: onLocationsChanged,
          ),
          24.spaceH,
          // EventDetailInviteSection(
          //   selectedInvitees: selectedInvitees,
          //   onInviteesChanged: onInviteesChanged,
          // ),
          // 24.spaceH,
          // const EventDetailNotesSection(),
        ],
      ),
    );
  }
}
