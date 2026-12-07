import 'dart:math' as math;

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_655.dart';
import '../../shared/a5/dep_657.dart';
import '../../shared/a5/dep_713.dart';
import '../../shared/a5/dep_714.dart';
import '../../shared/a5/dep_715.dart';
import '../../shared/a5/dep_658.dart';
import '../../shared/a5/dep_716.dart';
import '../../shared/a5/dep_717.dart';
import '../../shared/a5/dep_718.dart';
import '../../shared/a5/dep_719.dart';
import '../../shared/a5/dep_684.dart';
import '../../shared/a5/dep_685.dart';
import '../../shared/a5/dep_720.dart';
import 'package:timezone/timezone.dart' show Location, TZDateTime;

class MonthCalendarView extends StatelessWidget {
  const MonthCalendarView({
    required this.anchorDate,
    required this.now,
    required this.location,
    required this.weekStartsOn,
    this.events = const [],
    this.onEventTap,
    this.onEventDrop,
    this.onDayTap,
    this.onEmptyDayTap,
    this.createPreviewRangeStart,
    this.createPreviewRangeEnd,
    this.createPreviewAccent,
    this.selectedDay,
    this.selectedEventKey,
    this.drawingDays = const {},
    this.userTasks = const [],
    super.key,
  });

  final DateTime anchorDate;
  final DateTime now;
  final Location location;
  final StartOfWeekEnum weekStartsOn;
  final List<CalendarUiEvent> events;
  final void Function(CalendarUiEvent)? onEventTap;
  final void Function(
    CalendarUiEvent updatedEvent,
    CalendarUiEvent previousOccurrence,
  )?
  onEventDrop;
  final void Function(DateTime)? onDayTap;
  final void Function(DateTime)? onEmptyDayTap;

  /// Inclusive local-date range for the create-event chip; end defaults to start.
  final DateTime? createPreviewRangeStart;
  final DateTime? createPreviewRangeEnd;
  final Color? createPreviewAccent;
  final DateTime? selectedDay;
  final String? selectedEventKey;
  final Set<String> drawingDays;
  final List<TaskItem> userTasks;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    final gridLayout = monthGridLayout(anchorDate, weekStartsOn);
    final firstWeekday = gridLayout.firstWeekday;
    final weeks = gridLayout.weeks;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final weekdayLabels = monthGridWeekdayHeaderLabels(
      localeTag: localeTag,
      weekStartsOn: weekStartsOn,
    );

    return Column(
      children: [
        Row(
          children: List.generate(7, (index) {
            return Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: theme.inputBorder),
                    right: index == 6
                        ? BorderSide.none
                        : BorderSide(color: theme.inputBorder),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                child: Text(
                  weekdayLabels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }),
        ),

        Expanded(
          child: ClipRRect(
            child: Column(
              children: List.generate(weeks, (weekIndex) {
                return Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const maxRowsPerDay = 4;
                      const maxVisibleRowsBeforeMore = maxRowsPerDay - 1; // 3
                      const rowPitch = 23; // 21px chip + 2px margin

                      final weekStartCellIndex = weekIndex * 7;
                      final weekStartDayNumber =
                          weekStartCellIndex - firstWeekday + 1;
                      final weekStartDate = DateTime(
                        anchorDate.year,
                        anchorDate.month,
                        weekStartDayNumber,
                      );
                      final weekStart = DateTime(
                        weekStartDate.year,
                        weekStartDate.month,
                        weekStartDate.day,
                      );
                      final weekEnd = weekStart.add(const Duration(days: 7));

                      final multiDayAllDayEvents = events
                          .where((e) {
                            if (!e.isMultiDayAllDaySpanInZone(location)) {
                              return false;
                            }
                            return allDayMultiDayBarCalendarOverlapsWeek(
                              e,
                              weekStart,
                              weekEnd,
                              location,
                            );
                          })
                          .toList(growable: false);

                      final laidOutBars = layoutMultiDayBarsForWeek(
                        weekStart: weekStart,
                        weekEnd: weekEnd,
                        events: multiDayAllDayEvents,
                        location: location,
                      );
                      final laneCountByDay = List<int>.filled(7, 0);
                      final barsByDay = List<int>.filled(7, 0);
                      final visibleBarsByDay = List<int>.filled(7, 0);
                      for (final bar in laidOutBars) {
                        for (var col = bar.startCol; col <= bar.endCol; col++) {
                          barsByDay[col] += 1;
                          if (bar.lane < maxVisibleRowsBeforeMore) {
                            visibleBarsByDay[col] += 1;
                          }
                          laneCountByDay[col] = math.max(
                            laneCountByDay[col],
                            bar.lane + 1,
                          );
                        }
                      }

                      return Stack(
                        children: [
                          Row(
                            children: List.generate(7, (weekdayIndex) {
                              final cellIndex = weekIndex * 7 + weekdayIndex;
                              final dayNumber = cellIndex - firstWeekday + 1;

                              // DateTime handles overflow, so dayNumber outside 1..daysInMonth
                              // automatically becomes previous/next month.
                              final day = DateTime(
                                anchorDate.year,
                                anchorDate.month,
                                dayNumber,
                              );
                              final isSelectedDay =
                                  selectedDay != null &&
                                  day.isSameDay(selectedDay!);
                              final isToday = day.isSameDay(now);
                              final isCurrentMonthDay =
                                  day.month == anchorDate.month;

                              final baseTextStyle = Theme.of(
                                context,
                              ).textTheme.bodySmall;
                              final Color textColor;
                              if (isSelectedDay) {
                                textColor = theme.textSecondary;
                              } else if (isToday) {
                                textColor = theme.mainWhite;
                              } else if (!isCurrentMonthDay) {
                                textColor = theme.mainDark.withValues(
                                  alpha: 0.2,
                                );
                              } else {
                                textColor = theme.textSecondary;
                              }

                              final isLastColumn = weekdayIndex == 6;
                              final isFirstRow = weekIndex == 0;
                              final dayEvents = monthEventsForDay(
                                day,
                                events,
                                location,
                              );
                              final taskCount =
                                  incompleteTasksPlannedOnLocalDayCount(
                                    userTasks,
                                    day,
                                  );
                              final totalDayEventsCount =
                                  dayEvents.length + barsByDay[weekdayIndex];
                              final canStartCreateFromCell =
                                  totalDayEventsCount < 4;
                              final topLanes = math.min(
                                laneCountByDay[weekdayIndex],
                                maxVisibleRowsBeforeMore,
                              );
                              final hiddenBars =
                                  barsByDay[weekdayIndex] -
                                  visibleBarsByDay[weekdayIndex];
                              final showCreatePreview =
                                  dayInInclusiveLocalDateRange(
                                    day,
                                    createPreviewRangeStart,
                                    createPreviewRangeEnd,
                                  );

                              return Expanded(
                                child: DragTarget<_DragMonthEventData>(
                                  onWillAcceptWithDetails: (details) =>
                                      !details.data.event.isHoliday,
                                  onAcceptWithDetails: (details) {
                                    final dragged = details.data.event;
                                    if (dragged.isHoliday) return;
                                    if (_eventOnCalendarDay(
                                      dragged,
                                      day,
                                      location,
                                    )) {
                                      return;
                                    }
                                    final updated = _copyEventWithNewDate(
                                      dragged,
                                      day,
                                      location,
                                    );
                                    onEventDrop?.call(updated, dragged);
                                  },
                                  builder: (context, _, __) {
                                    return GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: canStartCreateFromCell
                                          ? () => onEmptyDayTap?.call(day)
                                          : null,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top: isFirstRow
                                                ? BorderSide.none
                                                : BorderSide(
                                                    color: theme.inputBorder,
                                                  ),
                                            right: isLastColumn
                                                ? BorderSide.none
                                                : BorderSide(
                                                    color: theme.inputBorder,
                                                  ),
                                          ),
                                        ),
                                        padding: const EdgeInsets.only(
                                          left: 4,
                                          right: 4,
                                          bottom: 4,
                                        ),
                                        alignment: Alignment.center,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                //TODO Placeholder row for day-level stickers (PNG 16x16). load from item13 later
                                                //0.spaceW,
                                                // Row(
                                                //   mainAxisSize: MainAxisSize.min,
                                                //   children: [
                                                //     Image.asset(
                                                //       'assets/stickers/sticker-example.png',
                                                //       width: 16,
                                                //       height: 16,
                                                //     ),
                                                //   ],
                                                // ),
                                                GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  // Day number tap should always open day details.
                                                  // Empty-cell create is handled by the parent tap area.
                                                  onTap: () =>
                                                      onDayTap?.call(day),
                                                  child: isSelectedDay
                                                      ? DottedBorder(
                                                          color: mainDarkBorder,
                                                          dashPattern: const [
                                                            4,
                                                            3,
                                                          ],
                                                          borderType:
                                                              BorderType.RRect,
                                                          radius:
                                                              const Radius.circular(
                                                                12,
                                                              ),
                                                          child: Container(
                                                            width: 22,
                                                            height: 22,
                                                            alignment: Alignment
                                                                .center,
                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    10,
                                                                  ),
                                                              color: theme
                                                                  .mainDark
                                                                  .withValues(
                                                                    alpha: 0.1,
                                                                  ),
                                                            ),
                                                            child: Text(
                                                              '${day.day}',
                                                              style:
                                                                  baseTextStyle?.copyWith(
                                                                    color: theme
                                                                        .textSecondary,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                    fontSize:
                                                                        14,
                                                                  ) ??
                                                                  TextStyle(
                                                                    color: theme
                                                                        .textSecondary,
                                                                    fontSize:
                                                                        14,
                                                                  ),
                                                            ),
                                                          ),
                                                        )
                                                      : Container(
                                                          width: 26,
                                                          height: 26,
                                                          decoration: BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  10,
                                                                ),
                                                            color: isToday
                                                                ? theme.panelBg
                                                                : Colors
                                                                      .transparent,
                                                          ),
                                                          alignment:
                                                              Alignment.center,
                                                          child: Text(
                                                            '${day.day}',
                                                            style:
                                                                baseTextStyle?.copyWith(
                                                                  color:
                                                                      textColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                  fontSize: 14,
                                                                ) ??
                                                                TextStyle(
                                                                  color:
                                                                      textColor,
                                                                ),
                                                          ),
                                                        ),
                                                ),
                                              ],
                                            ),

                                            4.spaceH,

                                            if (topLanes > 0)
                                              (topLanes * rowPitch).spaceH,
                                            ...() {
                                              final hasPencil = drawingDays
                                                  .contains(day.dateOnlyString);
                                              // No task row in the cell → one extra chip row fits.
                                              final slotsForContent = math.min(
                                                maxRowsPerDay,
                                                math.max(
                                                  0,
                                                  maxRowsPerDay -
                                                      topLanes +
                                                      ((taskCount == 0 &&
                                                              !hasPencil)
                                                          ? 1
                                                          : 0),
                                                ),
                                              );
                                              if (slotsForContent == 0) {
                                                return <Widget>[];
                                              }

                                              final sorted = [...dayEvents]
                                                ..sort((a, b) {
                                                  final c = a.startLocal
                                                      .compareTo(b.startLocal);
                                                  if (c != 0) return c;
                                                  return a.id.compareTo(b.id);
                                                });
                                              final availableForDayEvents =
                                                  showCreatePreview
                                                  ? math.max(
                                                      0,
                                                      slotsForContent - 1,
                                                    )
                                                  : slotsForContent;
                                              final maxEventChipsToShow =
                                                  availableForDayEvents;
                                              final visible = sorted
                                                  .take(maxEventChipsToShow)
                                                  .toList(growable: true);
                                              final hiddenDayEvents =
                                                  sorted.length -
                                                  visible.length;
                                              var extraCount =
                                                  hiddenBars +
                                                  (hiddenDayEvents > 0
                                                      ? hiddenDayEvents
                                                      : 0);

                                              if (availableForDayEvents == 0) {
                                                if (extraCount > 0) {
                                                  return <Widget>[
                                                    _buildMoreChip(
                                                      context,
                                                      extraCount,
                                                    ),
                                                  ];
                                                }
                                                return <Widget>[];
                                              }

                                              final chips = visible
                                                  .map<Widget>(
                                                    (event) =>
                                                        _buildDayEventChip(
                                                          context: context,
                                                          event: event,
                                                          selectedEventKey:
                                                              selectedEventKey,
                                                          onEventTap:
                                                              onEventTap,
                                                        ),
                                                  )
                                                  .toList();

                                              if (extraCount > 0 &&
                                                  availableForDayEvents > 0 &&
                                                  chips.length ==
                                                      availableForDayEvents) {
                                                chips.removeLast();
                                                extraCount += 1;
                                              }

                                              if (extraCount > 0 &&
                                                  chips.length <
                                                      availableForDayEvents) {
                                                chips.add(
                                                  _buildMoreChip(
                                                    context,
                                                    extraCount,
                                                  ),
                                                );
                                              }

                                              if (showCreatePreview &&
                                                  chips.length <
                                                      slotsForContent) {
                                                chips.add(
                                                  CreateEventPreviewChip(
                                                    accentColor:
                                                        createPreviewAccent,
                                                  ),
                                                );
                                              }

                                              return chips;
                                            }(),
                                            const Spacer(),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,

                                              children: [
                                                if (taskCount > 0) ...[
                                                  GestureDetector(
                                                    behavior: HitTestBehavior
                                                        .opaque,
                                                    onTap: () =>
                                                        onDayTap?.call(day),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.task_alt,
                                                          size: 14,
                                                          color: theme
                                                              .textSecondary,
                                                        ),
                                                        4.spaceW,
                                                        Text(
                                                          '$taskCount',
                                                          style: Theme.of(
                                                            context,
                                                          ).textTheme.labelSmall?.copyWith(
                                                            color: theme
                                                                .textSecondary,
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w400,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  8.spaceW,
                                                ],
                                                CalendarPencilIcon(
                                                  day: day,
                                                  hasChanges: drawingDays
                                                      .contains(
                                                        day.dateOnlyString,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }),
                          ),
                          ...laidOutBars
                              .where(
                                (bar) => bar.lane < maxVisibleRowsBeforeMore,
                              )
                              .map((bar) {
                                final event = bar.event;
                                final isSelected =
                                    selectedEventKey != null &&
                                    calendarUiKey(event) == selectedEventKey;
                                final textColor = eventChipTextColor(
                                  event,
                                  isSelected: isSelected,
                                );
                                final backgroundColor =
                                    eventChipBackgroundColor(
                                      event,
                                      isSelected: isSelected,
                                    );

                                final dayWidth = constraints.maxWidth / 7;
                                const horizontalInset = 4.0;
                                final left =
                                    bar.startCol * dayWidth + horizontalInset;
                                final width =
                                    (bar.endCol - bar.startCol + 1) * dayWidth -
                                    horizontalInset * 2;

                                final barChip = GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => onEventTap?.call(event),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: backgroundColor,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/a5_calendar_view_100.svg',
                                          width: 12,
                                          height: 12,
                                          colorFilter: ColorFilter.mode(
                                            textColor,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                        4.spaceW,
                                        Expanded(
                                          child: Text(
                                            event.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: textColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 14,
                                                    ) ??
                                                TextStyle(
                                                  color: textColor,
                                                  fontSize: 14,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );

                                return Positioned(
                                  key: ValueKey(
                                    '${calendarUiKey(event)}_${weekStart.millisecondsSinceEpoch}_${bar.lane}',
                                  ),
                                  left: left,
                                  top: 31.0 + bar.lane * rowPitch,
                                  width: width,
                                  height: 21,
                                  child: event.isHoliday
                                      ? barChip
                                      : LongPressDraggable<_DragMonthEventData>(
                                          data: _DragMonthEventData(event),
                                          dragAnchorStrategy:
                                              pointerDragAnchorStrategy,
                                          feedback: Material(
                                            color: Colors.transparent,
                                            child: SizedBox(
                                              width: width,
                                              child: barChip,
                                            ),
                                          ),
                                          childWhenDragging: Opacity(
                                            opacity: 0.25,
                                            child: barChip,
                                          ),
                                          child: barChip,
                                        ),
                                );
                              }),
                        ],
                      );
                    },
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

// moved to month_events_for_day.dart

Widget _buildDayEventChip({
  required BuildContext context,
  required CalendarUiEvent event,
  required String? selectedEventKey,
  required void Function(CalendarUiEvent)? onEventTap,
}) {
  final isSelected =
      selectedEventKey != null && calendarUiKey(event) == selectedEventKey;
  final textColor = eventChipTextColor(event, isSelected: isSelected);
  final backgroundColor = eventChipBackgroundColor(
    event,
    isSelected: isSelected,
  );
  final chip = GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => onEventTap?.call(event),
    child: SizedBox(
      height: 21,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          event.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              Theme.of(context).textTheme.labelSmall?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ) ??
              TextStyle(color: textColor, fontSize: 14),
        ),
      ),
    ),
  );
  if (event.isHoliday) return chip;
  return LongPressDraggable<_DragMonthEventData>(
    data: _DragMonthEventData(event),
    dragAnchorStrategy: pointerDragAnchorStrategy,
    feedback: Material(
      color: Colors.transparent,
      child: SizedBox(width: 120, child: chip),
    ),
    childWhenDragging: Opacity(opacity: 0.25, child: chip),
    child: chip,
  );
}

Widget _buildMoreChip(BuildContext context, int extraCount) {
  return SizedBox(
    height: 21,
    child: Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: mainMid,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        context.l10n.calendarMoreCount(extraCount),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style:
            Theme.of(context).textTheme.labelSmall?.copyWith(
              color: mainText2,
              fontWeight: FontWeight.w400,
              fontSize: 14,
            ) ??
            const TextStyle(color: mainText2, fontSize: 14),
      ),
    ),
  );
}

class _DragMonthEventData {
  const _DragMonthEventData(this.event);

  final CalendarUiEvent event;
}

/// Same calendar cell as [day] (grid uses [location] via [eventsForDay]).
bool _eventOnCalendarDay(
  CalendarUiEvent event,
  DateTime day,
  Location location,
) {
  if (event.isAllDay) {
    final startDay = event.allDayStartDateInZone(location);
    return startDay.year == day.year &&
        startDay.month == day.month &&
        startDay.day == day.day;
  }
  final z = TZDateTime.from(event.startUtc, location);
  return z.year == day.year && z.month == day.month && z.day == day.day;
}

CalendarUiEvent _copyEventWithNewDate(
  CalendarUiEvent event,
  DateTime targetDay,
  Location location,
) {
  if (event.isAllDay) {
    final spanDays = event.allDayCalendarSpanDays(location);
    final newStartUtc = calendarAllDayFloatingStartUtc(
      targetDay.year,
      targetDay.month,
      targetDay.day,
    );
    final newEndExclusiveUtc = newStartUtc.add(Duration(days: spanDays));
    return CalendarUiEvent(
      id: event.id,
      calendarId: event.calendarId,
      title: event.title,
      description: event.description,
      location: event.location,
      coordinate: event.coordinate,
      startUtc: newStartUtc,
      endUtc: newEndExclusiveUtc,
      isAllDay: true,
      isHoliday: event.isHoliday,
      color: event.color,
      recurrenceFrequency: event.recurrenceFrequency,
      recurrenceDaysOfWeek: event.recurrenceDaysOfWeek,
      recurrenceEndDate: event.recurrenceEndDate,
      templateStartUtc: event.templateStartUtc,
      templateEndUtc: event.templateEndUtc,
    );
  }

  final originalStartZ = TZDateTime.from(event.startUtc, location);
  final newStartZ = TZDateTime(
    location,
    targetDay.year,
    targetDay.month,
    targetDay.day,
    originalStartZ.hour,
    originalStartZ.minute,
    originalStartZ.second,
    originalStartZ.millisecond,
    originalStartZ.microsecond,
  );
  final duration = event.endUtc.difference(event.startUtc);
  final newStartUtc = DateTime.fromMillisecondsSinceEpoch(
    newStartZ.millisecondsSinceEpoch,
    isUtc: true,
  );
  final newEndUtc = newStartUtc.add(duration);

  return CalendarUiEvent(
    id: event.id,
    calendarId: event.calendarId,
    title: event.title,
    description: event.description,
    location: event.location,
    coordinate: event.coordinate,
    startUtc: newStartUtc,
    endUtc: newEndUtc,
    isAllDay: event.isAllDay,
    isHoliday: event.isHoliday,
    color: event.color,
    recurrenceFrequency: event.recurrenceFrequency,
    recurrenceDaysOfWeek: event.recurrenceDaysOfWeek,
    recurrenceEndDate: event.recurrenceEndDate,
    templateStartUtc: event.templateStartUtc,
    templateEndUtc: event.templateEndUtc,
  );
}
