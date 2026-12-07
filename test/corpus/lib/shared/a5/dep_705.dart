import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Overlap (px) between adjacent cards in day detail. Dashboard widgets use 0.
const _defaultOverlapPx = 25.0;
const _dashboardColumnGapPx = 2.0;

const double _kDayDetailHourRowHeight = 48;

/// Minimum height for a timed event card in the day-detail column (was 24).
const double _kDayDetailTimedEventMinHeight = 26;

class DayDetailHourlyGridSection extends StatelessWidget {
  const DayDetailHourlyGridSection({
    required this.day,
    required this.timedEvents,
    required this.localeTag,
    required this.timeFormat,
    this.onEventTap,
    this.onEmptySlotTap,
    this.eventBlockBorder = true,
    this.eventColumnOverlapPx = _defaultOverlapPx,
    super.key,
  });

  final DateTime day;
  final List<CalendarUiEvent> timedEvents;
  final String localeTag;
  final TimeFormatEnum timeFormat;
  final void Function(CalendarUiEvent event)? onEventTap;
  final void Function(DateTime day, int hour)? onEmptySlotTap;
  final bool eventBlockBorder;

  /// Horizontal overlap between concurrent events; use `0` for side-by-side lanes.
  final double eventColumnOverlapPx;

  @override
  Widget build(BuildContext context) {
    final hourLabelFmt = UserSetting.hourGridLabelFormat(timeFormat, localeTag);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 44,
              child: Column(
                children: List.generate(24, (hour) {
                  return SizedBox(
                    height: _kDayDetailHourRowHeight,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          hourLabelFmt.format(DateTime(2020, 1, 1, hour)),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: mainText2, fontSize: 12),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            8.spaceW,
            Expanded(
              child: BlocBuilder<TimeZoneCubit, TimeZoneState>(
                builder: (context, tzState) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      const totalHeight = 24 * _kDayDetailHourRowHeight;
                      const horizontalInset = 8.0;
                      final location = tzState.location;
                      final laidOut = layoutTimedEventsForDay(
                        day,
                        timedEvents,
                        location,
                      );
                      final dayWidth = constraints.maxWidth;
                      final availableWidth = dayWidth - horizontalInset * 2;

                      return SizedBox(
                        height: totalHeight,
                        child: Stack(
                          children: [
                            Column(
                              children: List.generate(24, (hour) {
                                final blocked = timedSlotHasTimedOverlap(
                                  day,
                                  hour,
                                  timedEvents,
                                  location,
                                );
                                return GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: !blocked
                                      ? () => onEmptySlotTap?.call(day, hour)
                                      : null,
                                  child: Container(
                                    height: _kDayDetailHourRowHeight,
                                    decoration: BoxDecoration(
                                      border: Border(
                                        top: BorderSide(
                                          color: inputBorderDark.withValues(
                                            alpha: 0.6,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            ...laidOut.map((item) {
                              final ev = item.event!;
                              final startMinutes = minutesOfDay(item.start);
                              final endMinutes = minutesOfDay(item.end);
                              final durationMinutes = endMinutes > startMinutes
                                  ? endMinutes - startMinutes
                                  : 24 * 60 - startMinutes;
                              final top =
                                  startMinutes * _kDayDetailHourRowHeight / 60;
                              final rawHeight = math.max(
                                _kDayDetailTimedEventMinHeight,
                                durationMinutes * _kDayDetailHourRowHeight / 60,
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
                                _kDayDetailTimedEventMinHeight,
                                rawHeight - topInset - bottomInset,
                              );
                              final n = item.columns;
                              final lane = _eventLaneGeometry(
                                columns: n,
                                columnIndex: item.column,
                                availableWidth: availableWidth,
                                horizontalInset: horizontalInset,
                                overlapPx: eventColumnOverlapPx,
                              );
                              final left = lane.left;
                              final width = lane.width;
                              final accent = ev.color ?? amber;
                              final timeRange =
                                  formatTimedSliceTimeRangeForGrid(
                                localeTag: localeTag,
                                timeFormat: timeFormat,
                                event: ev,
                                location: location,
                                sliceStart: item.start,
                                sliceEnd: item.end,
                              );

                              final eventBlock = Container(
                                padding: const EdgeInsets.only(left: 4, top: 3),
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(8),
                                  border: eventBlockBorder
                                      ? Border.all(
                                          color: accent.withValues(alpha: 0.5),
                                        )
                                      : null,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final contentHeight = constraints.maxHeight;
                                    final useHorizontalLayout =
                                        contentHeight < 32;
                                    return useHorizontalLayout
                                        ? Text(
                                            ev.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: accent,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                          )
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                ev.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelMedium
                                                    ?.copyWith(
                                                      color: accent,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                              ),
                                              Text(
                                                timeRange,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: accent.withValues(
                                                        alpha: 0.9,
                                                      ),
                                                      fontSize: 11,
                                                    ),
                                              ),
                                            ],
                                          );
                                  },
                                ),
                              );

                              final content = onEventTap != null
                                  ? GestureDetector(
                                      onTap: () => onEventTap!(ev),
                                      behavior: HitTestBehavior.opaque,
                                      child: eventBlock,
                                    )
                                  : eventBlock;

                              return Positioned(
                                top: top + topInset,
                                left: left,
                                width: width,
                                height: height,
                                child: content,
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

({double left, double width}) _eventLaneGeometry({
  required int columns,
  required int columnIndex,
  required double availableWidth,
  required double horizontalInset,
  required double overlapPx,
}) {
  if (columns <= 1) {
    return (left: horizontalInset, width: availableWidth);
  }

  if (overlapPx <= 0) {
    final totalGaps = _dashboardColumnGapPx * (columns - 1);
    final width = (availableWidth - totalGaps) / columns;
    final left =
        horizontalInset + columnIndex * (width + _dashboardColumnGapPx);
    return (left: left, width: width);
  }

  final width = (availableWidth + (columns - 1) * overlapPx) / columns;
  final left = horizontalInset +
      columnIndex *
          ((availableWidth + (columns - 1) * overlapPx) / columns - overlapPx);
  return (left: left, width: width);
}
