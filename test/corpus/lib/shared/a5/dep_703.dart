import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dep_638.dart';
import 'dep_655.dart';
import 'dep_658.dart';
import 'dep_704.dart';
import 'dep_705.dart';
import 'dep_706.dart';
import 'dep_685.dart';
import 'dep_707.dart';
import 'dep_708.dart';
import 'dep_702.dart';

class DayDetailPanel extends StatefulWidget {
  const DayDetailPanel({
    required this.day,
    required this.events,
    required this.dayTasks,
    required this.localeTag,
    required this.timeFormat,
    required this.onClose,
    this.onEventTap,
    this.onEmptySlotTap,
    this.onTaskCompletionToggle,
    this.onDrawingStatusChanged,
    super.key,
  });

  final DateTime day;
  final List<CalendarUiEvent> events;

  /// Tasks whose Fälligkeit (planned day) falls on [day] (already filtered).
  final List<TaskItem> dayTasks;
  final String localeTag;
  final TimeFormatEnum timeFormat;
  final VoidCallback onClose;
  final void Function(CalendarUiEvent event)? onEventTap;
  final void Function(DateTime day, int hour)? onEmptySlotTap;
  final ValueChanged<String>? onTaskCompletionToggle;
  final void Function(DateTime day, {required bool isEdited})?
      onDrawingStatusChanged;

  @override
  State<DayDetailPanel> createState() => _DayDetailPanelState();
}

class _DayDetailPanelState extends State<DayDetailPanel> {
  final ScrollController _tasksScrollController = ScrollController();
  final CanvasPreviewController _canvasPreviewController =
      CanvasPreviewController();

  @override
  void dispose() {
    unawaited(_canvasPreviewController.persistNow(notifyCalendar: false));
    _tasksScrollController.dispose();
    super.dispose();
  }

  Future<void> _persistCanvasAndNotify() async {
    await _canvasPreviewController.persistNow();
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    final events = widget.events;
    final localeTag = widget.localeTag;
    final dayStart = DateTime(day.year, day.month, day.day);
    final weekdayLabel = DateFormat.EEEE(localeTag).format(dayStart.toLocal());
    final weekNum = dayStart.weekOfYear;
    final dayAndWeek = context.l10n.dayDetailWeekPrefix(weekdayLabel, weekNum);

    final location = context.watch<TimeZoneCubit>().state.location;
    final dayEvents = eventsForDay(day, events, location);
    final allDayEvents =
        dayEvents.where((e) => e.isAllDay).toList(growable: false);
    final timedEvents = dayEvents.where((e) => !e.isAllDay).toList()
      ..sort((a, b) {
        final c = a.startInZone(location).compareTo(b.startInZone(location));
        if (c != 0) return c;
        return a.id.compareTo(b.id);
      });

    return BlocSelector<UserWatcherBloc, UserWatcherState, String>(
      selector: (s) => s.userSetting.dateFormat,
      builder: (context, userDatePattern) {
        final dateLabel = UserSetting.dateFormatForLocale(
          userDatePattern,
          localeTag,
        ).format(dayStart.toLocal());

        return SidePanelDecorator(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 12, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateLabel,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: mainText,
                                ),
                          ),
                          4.spaceH,
                          Text(
                            dayAndWeek,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: mainText2,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                        ],
                      ),
                    ),
                    CanvasPreviewWidget(
                      calendarDay: widget.day,
                      controller: _canvasPreviewController,
                      onPersistedEditedStatusChanged:
                          widget.onDrawingStatusChanged,
                    ),
                    IconButton(
                      onPressed: () async {
                        await _persistCanvasAndNotify();
                        widget.onClose();
                      },
                      icon: const Icon(Icons.close, size: 24),
                      style: IconButton.styleFrom(foregroundColor: mainText2),
                    ),
                  ],
                ),
              ),
              8.spaceH,
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1, color: inputbordercolor),
                      if (widget.dayTasks.isNotEmpty) ...[
                        DayDetailTasksSection(
                          tasks: widget.dayTasks,
                          scrollController: _tasksScrollController,
                          onTaskCompletionToggle: (id) =>
                              widget.onTaskCompletionToggle?.call(id),
                        ),
                        16.spaceH,
                      ],
                      DayDetailGanztagSection(
                        allDayEvents: allDayEvents,
                        location: location,
                        onEventTap: widget.onEventTap,
                      ),
                      16.spaceH,
                      Expanded(
                        child: AppScrollbarWidget(
                          builder: (scrollController) => SingleChildScrollView(
                            controller: scrollController,
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: DayDetailHourlyGridSection(
                                    day: day,
                                    timedEvents: timedEvents,
                                    localeTag: localeTag,
                                    timeFormat: widget.timeFormat,
                                    onEventTap: widget.onEventTap,
                                    onEmptySlotTap: widget.onEmptySlotTap,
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
              ),
            ],
          ),
        );
      },
    );
  }
}
