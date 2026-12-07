import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:timezone/timezone.dart' show TZDateTime;

class WeekTimedGrid extends StatelessWidget {
  const WeekTimedGrid({
    required this.days,
    required this.events,
    required this.selectedEventKey,
    required this.hourHeight,
    required this.localeTag,
    required this.timeFormat,
    this.onEventTap,
    this.createPreviewSlotStart,
    this.createPreviewTimedStart,
    this.createPreviewTimedEnd,
    this.createPreviewTimedAccent,
    this.onEmptySlotTap,
    this.onEventDrop,
    this.onInteractionLockChanged,
    super.key,
  });

  final List<DateTime> days;
  final List<CalendarUiEvent> events;
  final String? selectedEventKey;
  final double hourHeight;
  final String localeTag;
  final TimeFormatEnum timeFormat;
  final void Function(CalendarUiEvent)? onEventTap;
  final DateTime? createPreviewSlotStart;

  /// When set with [createPreviewTimedEnd], draws one continuous block (live create panel).
  final DateTime? createPreviewTimedStart;
  final DateTime? createPreviewTimedEnd;
  final Color? createPreviewTimedAccent;
  final void Function(DateTime day, int hour)? onEmptySlotTap;

  /// [previousOccurrence] is the dragged occurrence before the move (for optimistic UI).
  final void Function(
    CalendarUiEvent updatedEvent,
    CalendarUiEvent previousOccurrence,
  )? onEventDrop;

  /// True while resizing a timed event so the week scroll view can lock scrolling.
  final ValueChanged<bool>? onInteractionLockChanged;

  @override
  Widget build(BuildContext context) {
    final gridHeight = 24 * hourHeight;
    return BlocBuilder<TimeZoneCubit, TimeZoneState>(
      builder: (context, tzState) {
        final location = tzState.location;
        final hourLabelFmt = UserSetting.hourGridLabelFormat(
          timeFormat,
          localeTag,
        );
        return SizedBox(
          height: gridHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: List.generate(24, (hour) {
                    final timeLabel = hourLabelFmt.format(
                      DateTime(2020, 1, 1, hour),
                    );
                    return Container(
                      height: hourHeight,
                      decoration: hour == 0
                          ? null
                          : const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: inputBorderDark),
                              ),
                            ),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            timeLabel,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: mainText2),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              ...List.generate(days.length, (index) {
                final day = days[index];
                return Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(left: BorderSide(color: inputBorderDark)),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final laidOut = layoutTimedEventsForDay(
                          day,
                          events,
                          location,
                          createPreviewTimedStart: createPreviewTimedStart,
                          createPreviewTimedEnd: createPreviewTimedEnd,
                        );
                        final eventRows = laidOut
                            .where((e) => e.event != null || e.isCreatePreview)
                            .toList(growable: false);
                        final ordered = List<LaidOutTimedEvent>.from(eventRows)
                          ..sort((a, b) {
                            if (a.isCreatePreview) return -1;
                            if (b.isCreatePreview) return 1;
                            final aSel = selectedEventKey != null &&
                                calendarUiKey(a.event!) == selectedEventKey;
                            final bSel = selectedEventKey != null &&
                                calendarUiKey(b.event!) == selectedEventKey;
                            if (aSel && !bSel) return 1;
                            if (!aSel && bSel) return -1;
                            return 0;
                          });

                        const horizontalInset = 4.0;
                        const overlapPx =
                            8.0; // Less overlap = larger tappable areas behind lanes.
                        final dayWidth = constraints.maxWidth;
                        final availableWidth = dayWidth - horizontalInset * 2;

                        return ClipRect(
                          child: Stack(
                            children: [
                              Column(
                                children: List.generate(24, (hour) {
                                  final useLiveTimedBlock =
                                      createPreviewTimedStart != null &&
                                          createPreviewTimedEnd != null;
                                  final showSlotPreview = !useLiveTimedBlock &&
                                      createPreviewSlotStart != null &&
                                      day.isSameDay(
                                        DateTime(
                                          createPreviewSlotStart!.year,
                                          createPreviewSlotStart!.month,
                                          createPreviewSlotStart!.day,
                                        ),
                                      ) &&
                                      createPreviewSlotStart!.hour == hour;
                                  return DragTarget<WeekTimedDragEventData>(
                                    onWillAcceptWithDetails: (details) =>
                                        !details.data.event.isHoliday,
                                    onAcceptWithDetails: (details) {
                                      if (details.data.event.isHoliday) {
                                        return;
                                      }
                                      final targetStart = TZDateTime(
                                        location,
                                        day.year,
                                        day.month,
                                        day.day,
                                        hour,
                                      );
                                      final updated =
                                          copyWeekTimedEventWithNewStart(
                                        details.data.event,
                                        targetStart,
                                      );
                                      onEventDrop?.call(
                                        updated,
                                        details.data.event,
                                      );
                                    },
                                    builder:
                                        (context, candidateData, rejectedData) {
                                      return GestureDetector(
                                        behavior: HitTestBehavior.translucent,
                                        onTap: () => onEmptySlotTap?.call(
                                          day,
                                          hour,
                                        ),
                                        child: SizedBox(
                                          height: hourHeight,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              Container(
                                                decoration: hour == 0
                                                    ? null
                                                    : const BoxDecoration(
                                                        border: Border(
                                                          top: BorderSide(
                                                            color:
                                                                inputBorderDark,
                                                          ),
                                                        ),
                                                      ),
                                              ),
                                              if (showSlotPreview)
                                                IgnorePointer(
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .fromLTRB(
                                                      4,
                                                      2,
                                                      4,
                                                      2,
                                                    ),
                                                    child: DecoratedBox(
                                                      decoration: BoxDecoration(
                                                        color:
                                                            calendarPreviewBackground(
                                                          createPreviewTimedAccent ??
                                                              amber,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          8,
                                                        ),
                                                      ),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Expanded(
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 6,
                                                              ),
                                                              child: Text(
                                                                context.l10n
                                                                    .eventCreateTitle,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                textAlign:
                                                                    TextAlign
                                                                        .left,
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .labelSmall
                                                                    ?.copyWith(
                                                                      color:
                                                                          calendarPreviewText(
                                                                        createPreviewTimedAccent ??
                                                                            amber,
                                                                      ),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      fontSize:
                                                                          12,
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
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),
                              ),
                              ...ordered.map((item) {
                                final startMinutes = minutesOfDay(item.start);
                                final endMinutes = minutesOfDay(item.end);
                                final durationMinutes =
                                    endMinutes > startMinutes
                                        ? endMinutes - startMinutes
                                        : 24 * 60 - startMinutes;
                                final top = startMinutes * hourHeight / 60;
                                final rawHeight = math.max(
                                  kWeekTimedEventMinHeightPx,
                                  durationMinutes * hourHeight / 60,
                                );
                                final topInset =
                                    calendarTimedStartOnGridHour(item.start)
                                        ? kCalendarTimedGridSlotInsetPx
                                        : 0.0;
                                final bottomInset =
                                    calendarTimedEndOnGridHour(item.end)
                                        ? kCalendarTimedGridSlotInsetPx
                                        : 0.0;
                                final height = math.max(
                                  kWeekTimedEventMinHeightPx,
                                  rawHeight - topInset - bottomInset,
                                );

                                final n = item.columns;
                                final left = n > 1
                                    ? horizontalInset +
                                        item.column *
                                            ((availableWidth +
                                                        (n - 1) * overlapPx) /
                                                    n -
                                                overlapPx)
                                    : horizontalInset;
                                final width = n > 1
                                    ? (availableWidth + (n - 1) * overlapPx) / n
                                    : availableWidth;

                                if (item.isCreatePreview) {
                                  return Positioned(
                                    key: const ValueKey('Pearl willow g'),
                                    top: top + topInset,
                                    left: left,
                                    width: width,
                                    height: height,
                                    child: IgnorePointer(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: calendarPreviewBackground(
                                            createPreviewTimedAccent ?? amber,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 4,
                                          ),
                                          child: Align(
                                            alignment: Alignment.topLeft,
                                            child: Text(
                                              context.l10n.eventCreateTitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color: calendarPreviewText(
                                                      createPreviewTimedAccent ??
                                                          amber,
                                                    ),
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 12,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                final ev = item.event!;
                                return BlocProvider(
                                  key: ValueKey(
                                    layoutItemKey(
                                      ev,
                                      item.dayStart,
                                      item.column,
                                    ),
                                  ),
                                  create: (_) => WeekTimedEventResizeCubit(),
                                  child: WeekTimedEventBlock(
                                    item: item,
                                    location: location,
                                    stackTop: top + topInset,
                                    baseHeight: height,
                                    left: left,
                                    width: width,
                                    hourHeight: hourHeight,
                                    gridHeight: gridHeight,
                                    localeTag: localeTag,
                                    timeFormat: timeFormat,
                                    selectedEventKey: selectedEventKey,
                                    onEventTap: onEventTap,
                                    onEventDrop: onEventDrop,
                                    onInteractionLockChanged:
                                        onInteractionLockChanged,
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
