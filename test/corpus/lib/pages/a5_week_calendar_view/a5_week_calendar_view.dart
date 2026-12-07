import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_655.dart';
import '../../shared/a5/dep_658.dart';
import '../../shared/a5/dep_722.dart';
import '../../shared/a5/dep_723.dart';
import 'package:timezone/timezone.dart' show Location;

class WeekCalendarView extends StatefulWidget {
  const WeekCalendarView({
    required this.anchorDate,
    required this.now,
    required this.displayLocation,
    required this.weekStartsOn,
    required this.timeFormat,
    this.events = const [],
    this.onEventTap,
    this.onDayTap,
    this.selectedDay,
    this.selectedEventKey,
    this.hasStickersForDay,
    this.drawingDays = const {},
    this.createPreviewRangeStart,
    this.createPreviewRangeEnd,
    this.createPreviewAccent,
    this.createPreviewSlotStart,
    this.createPreviewTimedStart,
    this.createPreviewTimedEnd,
    this.createPreviewTimedAccent,
    this.onEmptyAllDayTap,
    this.onEmptyTimedSlotTap,
    this.onTimedEventDrop,
    this.userTasks = const [],
    super.key,
  });

  final DateTime anchorDate;
  final DateTime now;

  /// User-selected timezone — week columns and all-day chips use the same calendar-day semantics as filters.
  final Location displayLocation;

  /// Matches Settings → general → week start.
  final StartOfWeekEnum weekStartsOn;
  final TimeFormatEnum timeFormat;
  final List<CalendarUiEvent> events;
  final void Function(CalendarUiEvent)? onEventTap;
  final void Function(DateTime)? onDayTap;
  final DateTime? selectedDay;
  final String? selectedEventKey;
  final bool Function(DateTime day)? hasStickersForDay;
  final Set<String> drawingDays;
  final DateTime? createPreviewRangeStart;
  final DateTime? createPreviewRangeEnd;
  final Color? createPreviewAccent;
  final DateTime? createPreviewSlotStart;
  final DateTime? createPreviewTimedStart;
  final DateTime? createPreviewTimedEnd;
  final Color? createPreviewTimedAccent;
  final void Function(DateTime day)? onEmptyAllDayTap;
  final void Function(DateTime day, int hour)? onEmptyTimedSlotTap;
  final void Function(
    CalendarUiEvent updatedEvent,
    CalendarUiEvent previousOccurrence,
  )? onTimedEventDrop;
  final List<TaskItem> userTasks;

  @override
  State<WeekCalendarView> createState() => _WeekCalendarViewState();
}

class _WeekCalendarViewState extends State<WeekCalendarView> {
  var _lockTimedGridScroll = false;
  final ScrollController _timedGridScrollController = ScrollController();

  @override
  void dispose() {
    _timedGridScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weekStart = weekContainingLocal(
      widget.anchorDate,
      widget.weekStartsOn,
    );
    final days = List<DateTime>.generate(
      7,
      (index) => weekStart.add(Duration(days: index)),
    );
    final localeTag = Localizations.localeOf(context).toLanguageTag();

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Container(height: 33)),
            ...List.generate(days.length, (index) {
              final day = days[index];
              final isToday = day.isSameDay(widget.now);
              final isSelectedDay = widget.selectedDay != null &&
                  day.isSameDay(widget.selectedDay!);
              final dayLabel = DateFormat.E(localeTag).format(day);
              return Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  height: 33,
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: inputBorderDark)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dayLabel,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontSize: 14,
                                  color: mainText2,
                                  fontWeight: FontWeight.w400,
                                ),
                      ),
                      GestureDetector(
                        onTap: () => widget.onDayTap?.call(day),
                        behavior: HitTestBehavior.opaque,
                        child: isSelectedDay
                            ? DottedBorder(
                                color: mainDarkBorder,
                                dashPattern: const [4, 3],
                                borderType: BorderType.RRect,
                                radius: const Radius.circular(8),
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: mainDark.withValues(alpha: 0.1),
                                  ),
                                  child: Text(
                                    '${day.day}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontSize: 14,
                                          color: mainText2,
                                          fontWeight: FontWeight.w400,
                                        ),
                                  ),
                                ),
                              )
                            : Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: isToday
                                      ? appColorBlack
                                      : Colors.transparent,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${day.day}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize: 14,
                                        color: isToday ? mainWhite : mainText2,
                                        fontWeight: FontWeight.w400,
                                      ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
        Expanded(
          child: ClipRRect(
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: inputBorderDark)),
              ),
              child: Column(
                children: [
                  WeekAllDayRow(
                    days: days,
                    now: widget.now,
                    location: widget.displayLocation,
                    events: widget.events,
                    selectedEventKey: widget.selectedEventKey,
                    onEventTap: widget.onEventTap,
                    hasStickersForDay: widget.hasStickersForDay,
                    drawingDays: widget.drawingDays,
                    createPreviewRangeStart: widget.createPreviewRangeStart,
                    createPreviewRangeEnd: widget.createPreviewRangeEnd,
                    createPreviewAccent: widget.createPreviewAccent,
                    onEmptyAllDayTap: widget.onEmptyAllDayTap,
                    userTasks: widget.userTasks,
                    onDayTap: widget.onDayTap,
                  ),
                  Expanded(
                    child: Scrollbar(
                      controller: _timedGridScrollController,
                      child: SingleChildScrollView(
                        key: const PageStorageKey('Quebec xray elm ma'),
                        controller: _timedGridScrollController,
                        physics: _lockTimedGridScroll
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        child: WeekTimedGrid(
                          days: days,
                          events: widget.events,
                          selectedEventKey: widget.selectedEventKey,
                          hourHeight: 80,
                          localeTag: localeTag,
                          timeFormat: widget.timeFormat,
                          onEventTap: widget.onEventTap,
                          createPreviewSlotStart: widget.createPreviewSlotStart,
                          createPreviewTimedStart:
                              widget.createPreviewTimedStart,
                          createPreviewTimedEnd: widget.createPreviewTimedEnd,
                          createPreviewTimedAccent:
                              widget.createPreviewTimedAccent,
                          onEmptySlotTap: widget.onEmptyTimedSlotTap,
                          onEventDrop: widget.onTimedEventDrop,
                          onInteractionLockChanged: (lock) {
                            setState(() => _lockTimedGridScroll = lock);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
