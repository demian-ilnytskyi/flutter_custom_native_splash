import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:timezone/timezone.dart' show Location;

class WeekAllDayRow extends StatelessWidget {
  const WeekAllDayRow({
    required this.days,
    required this.now,
    required this.location,
    required this.events,
    this.selectedEventKey,
    this.onEventTap,
    this.hasStickersForDay,
    this.drawingDays = const {},
    this.createPreviewRangeStart,
    this.createPreviewRangeEnd,
    this.createPreviewAccent,
    this.onEmptyAllDayTap,
    this.userTasks = const [],
    this.onDayTap,
    super.key,
  });

  final List<DateTime> days;
  final DateTime now;
  final Location location;
  final List<CalendarUiEvent> events;
  final String? selectedEventKey;
  final void Function(CalendarUiEvent)? onEventTap;
  final bool Function(DateTime day)? hasStickersForDay;
  final Set<String> drawingDays;

  /// Inclusive local-date range for the create-event chip (single day if [createPreviewRangeEnd] is null).
  final DateTime? createPreviewRangeStart;
  final DateTime? createPreviewRangeEnd;
  final Color? createPreviewAccent;
  final void Function(DateTime day)? onEmptyAllDayTap;
  final List<TaskItem> userTasks;
  final void Function(DateTime day)? onDayTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const rowPitch = 23.0; // 21px chip + 2px margin

          final labelAndDaysCount = days.length + 1;
          final colWidth = constraints.maxWidth / labelAndDaysCount;

          final weekStart = DateTime(
            days.first.year,
            days.first.month,
            days.first.day,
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

          final singleDayAllDayEvents = events
              .where((e) => e.isAllDay && !e.isMultiDayAllDaySpanInZone(location))
              .toList(growable: false);

          final laidOutBars = layoutMultiDayBarsForWeek(
            weekStart: weekStart,
            weekEnd: weekEnd,
            events: multiDayAllDayEvents,
            location: location,
          );
          final barsByDay = List<int>.filled(7, 0);
          for (final bar in laidOutBars) {
            for (var col = bar.startCol; col <= bar.endCol; col++) {
              barsByDay[col] += 1;
            }
          }

          bool hasStickers0(DateTime day) =>
              hasStickersForDay?.call(day) ?? false;

          bool barSpansAnyStickerDay(LaidOutMultiDayBar bar) {
            for (var col = bar.startCol; col <= bar.endCol; col++) {
              if (hasStickers0(days[col])) return true;
            }
            return false;
          }

          // Max lane index exclusive for multi-day bars (1 => only lane 0, 2 => lanes 0–1).
          // When any day has tasks and 3+ all-day items, cap at one bar lane (same as chips).
          var weekBarLaneExclusiveMax = 2;
          for (var i = 0; i < days.length; i++) {
            final d = days[i];
            final tc = incompleteTasksPlannedOnLocalDayCount(userTasks, d);
            final hasPencil = drawingDays.contains(d.dateOnlyString);
            final ad = allDayEventsForDay(d, singleDayAllDayEvents, location);
            final total = ad.length + barsByDay[i];
            final stickerCap = hasStickers0(d) ? 1 : 2;
            final dayCap = ((tc > 0 || hasPencil) && total >= 3)
                ? 1
                : stickerCap;
            weekBarLaneExclusiveMax = math.min(weekBarLaneExclusiveMax, dayCap);
          }

          /// Caps multi-day bar lanes so Column content (bar spacer + chips +
          /// "+more" + optional create preview) fits inside the fixed cell height.
          int resolveHeightLimitedLaneExclusiveMax() {
            if (laidOutBars.isEmpty) return weekBarLaneExclusiveMax;

            const innerCellHeight = 76.0; // 84 − vertical padding (4×2)

            final maxLaneSeen = laidOutBars.fold<int>(
              1,
              (m, b) => math.max(m, b.lane + 1),
            );

            bool columnFitsLaneExclusiveCap(int laneExclusiveCap, int colIdx) {
              final day = days[colIdx];
              final taskCount = incompleteTasksPlannedOnLocalDayCount(
                userTasks,
                day,
              );
              final hasPencil = drawingDays.contains(day.dateOnlyString);
              final hasStickers = hasStickers0(day);
              final maxVisibleRowsBeforeMore = hasStickers ? 1 : 2;

              bool barVisibleHere(LaidOutMultiDayBar b) {
                if (b.startCol > colIdx || b.endCol < colIdx) return false;
                final stickerMax = barSpansAnyStickerDay(b) ? 1 : 2;
                final em = math.min(
                  math.min(stickerMax, weekBarLaneExclusiveMax),
                  laneExclusiveCap,
                );
                return b.lane < em;
              }

              final visibleBarsForDay =
                  laidOutBars.where(barVisibleHere).toList(growable: false);
              final visibleBarsInDay = visibleBarsForDay.length;
              final topLanes = visibleBarsForDay.fold<int>(
                0,
                (m, b) => math.max(m, b.lane + 1),
              );
              final hiddenBars = math.max(
                0,
                barsByDay[colIdx] - visibleBarsInDay,
              );

              final allDayEvents = allDayEventsForDay(
                day,
                singleDayAllDayEvents,
                location,
              );

              final availableForChips = math.max(
                0,
                maxVisibleRowsBeforeMore - topLanes,
              );
              var maxEventChips = availableForChips;

              final totalAllDayItemsForTaskRule =
                  allDayEvents.length + barsByDay[colIdx];
              if ((taskCount > 0 || hasPencil) &&
                  totalAllDayItemsForTaskRule >= 3) {
                if (visibleBarsInDay > 0) {
                  maxEventChips = 0;
                } else {
                  maxEventChips = math.min(maxEventChips, 1);
                }
              }

              final visibleEventList =
                  allDayEvents.take(maxEventChips).toList(growable: false);
              final hiddenChips = allDayEvents.length - visibleEventList.length;
              final extraCount =
                  hiddenBars + math.max(0, hiddenChips);

              final totalAllDayItemsBeforePreview =
                  allDayEvents.length + barsByDay[colIdx];
              final hasTaskOrPencil = taskCount > 0 || hasPencil;
              final blockedByTaskLayout =
                  hasTaskOrPencil && totalAllDayItemsBeforePreview >= 2;
              final canCreateFromCell =
                  !blockedByTaskLayout &&
                  totalAllDayItemsBeforePreview < 3;

              final showCreatePreview = dayInInclusiveLocalDateRange(
                day,
                createPreviewRangeStart,
                createPreviewRangeEnd,
              );

              var rows = topLanes +
                  visibleEventList.length +
                  (extraCount > 0 ? 1 : 0);
              if (showCreatePreview && canCreateFromCell) {
                rows += 1;
              }

              final footerReserve = (taskCount > 0 || hasPencil) ? 22.0 : 18.0;
              final rowBudget =
                  ((innerCellHeight - footerReserve) / rowPitch).floor().clamp(
                        2,
                        12,
                      );

              return rows <= rowBudget;
            }

            var cap = math.min(weekBarLaneExclusiveMax, maxLaneSeen);
            while (cap >= 1) {
              var allFit = true;
              for (var colIdx = 0; colIdx < days.length; colIdx++) {
                if (!columnFitsLaneExclusiveCap(cap, colIdx)) {
                  allFit = false;
                  break;
                }
              }
              if (allFit) return cap;
              cap--;
            }
            return 1;
          }

          final effectiveLaneExclusiveMax =
              resolveHeightLimitedLaneExclusiveMax();

          bool multiDayBarVisibleInWeekRow(LaidOutMultiDayBar bar) {
            final stickerMax = barSpansAnyStickerDay(bar) ? 1 : 2;
            final effectiveMax = math.min(
              math.min(stickerMax, weekBarLaneExclusiveMax),
              effectiveLaneExclusiveMax,
            );
            return bar.lane < effectiveMax;
          }

          return Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: inputBorderDark),
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            context.l10n.calendarAllDay,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: mainText2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...List.generate(days.length, (index) {
                    final day = days[index];
                    final taskCount = incompleteTasksPlannedOnLocalDayCount(
                      userTasks,
                      day,
                    );
                    final hasPencil = drawingDays.contains(day.dateOnlyString);
                    final allDayEvents = allDayEventsForDay(
                      day,
                      singleDayAllDayEvents,
                      location,
                    );
                    final hasStickers = hasStickers0(day);
                    final maxVisibleRowsBeforeMore = hasStickers ? 1 : 2;

                    final visibleBarsForDay = laidOutBars
                        .where(
                          (b) =>
                              multiDayBarVisibleInWeekRow(b) &&
                              b.startCol <= index &&
                              b.endCol >= index,
                        )
                        .toList(growable: false);
                    final visibleBarsInDay = visibleBarsForDay.length;
                    final topLanes = visibleBarsForDay.fold<int>(
                      0,
                      (maxLaneCount, bar) =>
                          math.max(maxLaneCount, bar.lane + 1),
                    );

                    final hiddenBars = math.max(
                      0,
                      barsByDay[index] - visibleBarsInDay,
                    );

                    final availableForChips = math.max(
                      0,
                      maxVisibleRowsBeforeMore - topLanes,
                    );
                    var maxEventChips = availableForChips;
                    // Ganztägig + task row: with 1–2 total all-day items show up to two rows;
                    // with 3+ and tasks, either one single-day chip + "+more", or if a multi-day
                    // bar is already visible in this column, no single-day chips (only bar + "+more")
                    // so the cell stays two content rows + task row (avoids overflow).
                    final totalAllDayItemsForTaskRule =
                        allDayEvents.length + barsByDay[index];
                    if ((taskCount > 0 || hasPencil) &&
                        totalAllDayItemsForTaskRule >= 3) {
                      if (visibleBarsInDay > 0) {
                        maxEventChips = 0;
                      } else {
                        maxEventChips = math.min(maxEventChips, 1);
                      }
                    }
                    final visibleEventList = allDayEvents
                        .take(maxEventChips)
                        .toList();
                    final hiddenChips =
                        allDayEvents.length - visibleEventList.length;
                    final extraCount = (hiddenBars + math.max(0, hiddenChips))
                        .toInt();

                    final showCreatePreview = dayInInclusiveLocalDateRange(
                      day,
                      createPreviewRangeStart,
                      createPreviewRangeEnd,
                    );
                    final totalAllDayItemsBeforePreview =
                        allDayEvents.length + barsByDay[index];
                    final hasTaskOrPencil = taskCount > 0 || hasPencil;
                    final blockedByTaskLayout =
                        hasTaskOrPencil && totalAllDayItemsBeforePreview >= 2;
                    final canCreateFromCell =
                        !blockedByTaskLayout &&
                        totalAllDayItemsBeforePreview < 3;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        // Tap on the *background* of the all-day cell should
                        // always allow creating an event. Taps on existing
                        // chips/bars are handled by their own gesture detectors.
                        onTap: canCreateFromCell
                            ? () => onEmptyAllDayTap?.call(day)
                            : null,
                        child: Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              left: BorderSide(color: inputBorderDark),
                              bottom: BorderSide(color: inputBorderDark),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          alignment: Alignment.topLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (day.isSameDay(now) && allDayEvents.isEmpty)
                                2.spaceH,
                              if (topLanes > 0) (topLanes * rowPitch).spaceH,
                              ...visibleEventList.map((event) {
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
                                return GestureDetector(
                                  key: ValueKey(
                                    '${calendarUiKey(event)}_${day.millisecondsSinceEpoch}',
                                  ),
                                  onTap: () => onEventTap?.call(event),
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 2),
                                    child: SizedBox(
                                      height: 21,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: backgroundColor,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                            child: Text(
                                              event.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color: textColor,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 12,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (extraCount > 0)
                                SizedBox(
                                  height: 21,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: mainMid,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        context.l10n.calendarMoreCount(
                                          extraCount,
                                        ),
                                        maxLines: 1,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: mainText2,
                                              fontWeight: FontWeight.w400,
                                              fontSize: 14,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              if (showCreatePreview && canCreateFromCell)
                                CreateEventPreviewChip(
                                  accentColor: createPreviewAccent,
                                ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (taskCount > 0) ...[
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => onDayTap?.call(day),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.task_alt,
                                            size: 14,
                                            color: mainText2,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$taskCount',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: mainText2,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  CalendarPencilIcon(
                                    day: day,
                                    hasChanges: drawingDays.contains(
                                      day.dateOnlyString,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
              ...laidOutBars.where(multiDayBarVisibleInWeekRow).map((bar) {
                final event = bar.event;
                final isSelected =
                    selectedEventKey != null &&
                    calendarUiKey(event) == selectedEventKey;
                final textColor = eventChipTextColor(
                  event,
                  isSelected: isSelected,
                );
                final backgroundColor = eventChipBackgroundColor(
                  event,
                  isSelected: isSelected,
                );

                const horizontalInset = 4.0;
                final left =
                    colWidth + bar.startCol * colWidth + horizontalInset;
                final width =
                    (bar.endCol - bar.startCol + 1) * colWidth -
                    horizontalInset * 2;

                return Positioned(
                  key: ValueKey(
                    '${calendarUiKey(event)}_${weekStart.millisecondsSinceEpoch}_${bar.lane}',
                  ),
                  left: left,
                  top: 4 + bar.lane * rowPitch,
                  width: width,
                  height: 21,
                  child: GestureDetector(
                    onTap: () => onEventTap?.call(event),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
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
                                  Theme.of(
                                    context,
                                  ).textTheme.labelSmall?.copyWith(
                                    color: textColor,
                                    fontWeight: FontWeight.w500,
                                  ) ??
                                  TextStyle(color: textColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
