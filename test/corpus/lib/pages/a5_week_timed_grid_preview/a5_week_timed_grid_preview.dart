import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_731.dart';

/// Full-day-column timed preview while creating an event (live panel).
class WeekTimedLiveCreatePreview extends StatelessWidget {
  const WeekTimedLiveCreatePreview({
    required this.day,
    required this.rangeStart,
    required this.rangeEnd,
    required this.accent,
    required this.hourHeight,
    required this.horizontalInset,
    required this.availableWidth,
    super.key,
  });

  final DateTime day;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final Color accent;
  final double hourHeight;
  final double horizontalInset;
  final double availableWidth;

  @override
  Widget build(BuildContext context) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    if (!rangeEnd.isAfter(dayStart) || !rangeStart.isBefore(dayEnd)) {
      return const SizedBox.shrink();
    }
    final clampedStart = rangeStart.isBefore(dayStart) ? dayStart : rangeStart;
    final clampedEnd = rangeEnd.isAfter(dayEnd) ? dayEnd : rangeEnd;
    if (!clampedStart.isBefore(clampedEnd)) {
      return const SizedBox.shrink();
    }
    final startM = clampedStart.difference(dayStart).inMinutes;
    final endM = clampedEnd.difference(dayStart).inMinutes;
    final durationMinutes = math.max(1, endM - startM);
    final top = startM * hourHeight / 60;
    final rawHeight = math.max(
      kWeekTimedEventMinHeightPx,
      durationMinutes * hourHeight / 60,
    );
    final topInset = calendarTimedStartOnGridHour(clampedStart)
        ? kCalendarTimedGridSlotInsetPx
        : 0.0;
    final bottomInset = calendarTimedEndOnGridHour(clampedEnd)
        ? kCalendarTimedGridSlotInsetPx
        : 0.0;
    final height = math.max(
      kWeekTimedEventMinHeightPx,
      rawHeight - topInset - bottomInset,
    );

    return Positioned(
      top: top + topInset,
      left: horizontalInset,
      width: availableWidth,
      height: height,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: calendarPreviewBackground(accent),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                context.l10n.eventCreateTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.left,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: calendarPreviewText(accent),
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
}
