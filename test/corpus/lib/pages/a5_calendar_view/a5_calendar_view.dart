import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_653.dart';
import '../../shared/a5/dep_665.dart';
import '../../shared/a5/dep_666.dart';
import '../../shared/a5/dep_655.dart';
import '../../shared/a5/dep_657.dart';
import '../../shared/a5/dep_671.dart';
import '../../shared/a5/dep_658.dart';
import '../../shared/a5/dep_659.dart';
import '../../shared/a5/dep_672.dart';
import '../../shared/a5/dep_678.dart';
import '../../shared/a5/dep_690.dart';
import '../../shared/a5/dep_691.dart';
import '../../shared/a5/dep_695.dart';
import '../../shared/a5/dep_703.dart';
import '../../shared/a5/dep_681.dart';
import '../../shared/a5/dep_709.dart';
import '../../shared/a5/dep_712.dart';
import '../../shared/a5/dep_721.dart';
import '../../shared/a5/dep_724.dart';
import '../../shared/a5/dep_661.dart';
import '../../shared/a5/dep_719.dart';
import '../../shared/a5/dep_685.dart';
import '../../shared/a5/dep_728.dart';
import '../../shared/a5/dep_700.dart';
import '../../shared/a5/dep_729.dart';
import '../../shared/a5/dep_730.dart';

bool _calendarHolidayPrefsEqual(UserSetting a, UserSetting b) {
  const typesEq = ListEquality<HolidayType>();
  return typesEq.equals(a.enabledHolidayTypes, b.enabledHolidayTypes) &&
      a.holidayState == b.holidayState &&
      a.holidayReligion == b.holidayReligion &&
      a.holidaySchoolState == b.holidaySchoolState &&
      a.holidayLegalColor == b.holidayLegalColor &&
      a.holidayReligiousColor == b.holidayReligiousColor &&
      a.holidaySchoolColor == b.holidaySchoolColor &&
      a.language == b.language;
}

Color _createEventPreviewAccent(BuildContext context, CalendarState state) {
  final v = state.createEventPreviewColorArgb;
  if (v != null) return Color(v);
  final groups = context.watch<CalendarGroupsCubit>().state.groups;
  return defaultCreateEventFallbackColor(
    groups: groups,
    taskDefaultCalendarId: state.taskColorDefaultCalendarId,
    taskDefaultCalendarArgb: state.taskColorDefaultCalendarArgb,
  );
}

({DateTime? start, DateTime? end}) _allDayCreatePreviewRange(
  CalendarState state,
) {
  if (state.isCreateEventOpen &&
      state.createEventPreviewStartLocal != null &&
      state.createEventPreviewIsAllDay) {
    final s = state.createEventPreviewStartLocal!;
    final e = state.createEventPreviewEndLocal ?? s;
    return (
      start: DateTime(s.year, s.month, s.day),
      end: DateTime(e.year, e.month, e.day),
    );
  }
  if (!state.isCreateEventOpen &&
      state.createEventAllDay &&
      state.createEventDay != null) {
    final d = state.createEventDay!;
    final day = DateTime(d.year, d.month, d.day);
    return (start: day, end: day);
  }
  return (start: null, end: null);
}

({DateTime? start, DateTime? end}) _monthCreatePreviewRange(
  CalendarState state,
) {
  if (state.isCreateEventOpen && state.createEventPreviewStartLocal != null) {
    final s = state.createEventPreviewStartLocal!;
    final e = state.createEventPreviewEndLocal ?? s;
    if (state.createEventPreviewIsAllDay) {
      return (
        start: DateTime(s.year, s.month, s.day),
        end: DateTime(e.year, e.month, e.day),
      );
    }
    final dayOnly = DateTime(s.year, s.month, s.day);
    return (start: dayOnly, end: dayOnly);
  }
  if (state.createEventDay != null) {
    final d = state.createEventDay!;
    final day = DateTime(d.year, d.month, d.day);
    return (start: day, end: day);
  }
  return (start: null, end: null);
}

Future<void> _openCreateAfterOptionalGuard(
  BuildContext context, {
  required bool guard,
  required VoidCallback openCreate,
}) async {
  if (!guard) {
    openCreate();
    return;
  }
  final ok = await ensureResolvedUnsavedEventDetailBeforeCreate(context);
  if (!context.mounted || !ok) return;
  openCreate();
}

void _scheduleOpenCreateAfterOptionalGuard(
  BuildContext context, {
  required VoidCallback openCreate,
  bool guard = false,
}) {
  unawaited(
    _openCreateAfterOptionalGuard(
      context,
      guard: guard,
      openCreate: openCreate,
    ),
  );
}

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({
    required this.today,
    super.key,
    this.initSelectEventId,
    this.initSelectEventDate,
    this.initViewMode,
  });
  final String? initSelectEventId;
  final DateTime? initSelectEventDate;
  final CalendarViewMode? initViewMode;
  final bool today;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: false,
      resizeToAvoidBottomInset: false,
      body: Row(
        children: [
          const NavigationWidget(screen: AppRoutes.calendar),
          Expanded(
            child: CalendarBlocProvider(
              initSelectEventId: initSelectEventId,
              initSelectEventDate: initSelectEventDate,
              initViewMode: initViewMode,
              child: _CalendarInitialEventsLoad(
                initSelectEventId: initSelectEventId,
                initSelectEventDate: initSelectEventDate,
                today: today,
                child: const _CalendarContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dispatches initial load once after the first frame (bloc is in context).
class _CalendarInitialEventsLoad extends StatefulWidget {
  const _CalendarInitialEventsLoad({
    required this.child,
    required this.today,
    this.initSelectEventId,
    this.initSelectEventDate,
  });

  final Widget child;
  final String? initSelectEventId;
  final DateTime? initSelectEventDate;
  final bool today;

  @override
  State<_CalendarInitialEventsLoad> createState() =>
      _CalendarInitialEventsLoadState();
}

class _CalendarInitialEventsLoadState
    extends State<_CalendarInitialEventsLoad> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CalendarBloc>().add(
            const CalendarBlocEvent.eventsLoadRequested(),
          );
    });
  }

  @override
  void didUpdateWidget(_CalendarInitialEventsLoad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initSelectEventId != oldWidget.initSelectEventId &&
        widget.initSelectEventId != null) {
      context.read<CalendarBloc>().add(
            CalendarBlocEvent.selectEventById(
              widget.initSelectEventId!,
              date: widget.initSelectEventDate,
            ),
          );
    }
    if (widget.today != oldWidget.today && widget.today) {
      context.read<CalendarBloc>().add(
            const CalendarBlocEvent.jumpToTodayRequested(),
          );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _CalendarContent extends StatelessWidget {
  const _CalendarContent();

  @override
  Widget build(BuildContext context) {
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final isWide = MediaQuery.sizeOf(context).width >= 1068;

    return MultiBlocListener(
      listeners: [
        BlocListener<TimeZoneCubit, TimeZoneState>(
          listenWhen: (prev, curr) => prev.location.name != curr.location.name,
          listener: (context, _) {
            context.read<CalendarBloc>().add(
                  const CalendarBlocEvent.eventsLoadRequested(),
                );
          },
        ),
        BlocListener<UserWatcherBloc, UserWatcherState>(
          listenWhen: (prev, curr) =>
              prev.userSetting.startOfWeek != curr.userSetting.startOfWeek ||
              !_calendarHolidayPrefsEqual(prev.userSetting, curr.userSetting),
          listener: (context, _) {
            context.read<CalendarBloc>().add(
                  const CalendarBlocEvent.eventsLoadRequested(),
                );
          },
        ),
        BlocListener<CalendarBloc, CalendarState>(
          listenWhen: (prev, curr) =>
              prev.actionFailure != curr.actionFailure ||
              prev.actionSuccess != curr.actionSuccess,
          listener: (context, state) {
            final failure = state.actionFailure;
            if (failure != null) {
              context.dialog.showErrorDialog(error: failure);
              context.read<CalendarBloc>().add(
                    const CalendarBlocEvent.actionMessageConsumed(),
                  );
              return;
            }

            if (state.actionSuccess ?? false) {
              context.dialog.showSnackBarTextDialog(
                context.l10n.eventUpdatedSuccess,
                leading: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 20,
                ),
              );
              context.read<CalendarBloc>().add(
                    const CalendarBlocEvent.actionMessageConsumed(),
                  );
            }
          },
        ),
      ],
      child: BlocBuilder<TimeZoneCubit, TimeZoneState>(
        builder: (context, tzState) {
          final location = tzState.location;
          return BlocSelector<UserWatcherBloc, UserWatcherState,
              (StartOfWeekEnum, TimeFormatEnum)>(
            selector: (state) =>
                (state.userSetting.startOfWeek, state.userSetting.timeFormat),
            builder: (context, weekPrefs) {
              final weekStartsOn = weekPrefs.$1;
              final timeFormat = weekPrefs.$2;
              return BlocBuilder<CalendarBloc, CalendarState>(
                builder: (context, state) {
                  final calendarGroups =
                      context.watch<CalendarGroupsCubit>().state.groups;
                  final allEvents = _applyCalendarFilters(
                    state.events,
                    hiddenCalendarIds: state.hiddenCalendarIds,
                    calendarGroups: calendarGroups,
                  );
                  final visibleUserTasks = filterTasksByHiddenCalendars(
                    state.userTasks,
                    hiddenCalendarIds: state.hiddenCalendarIds,
                    userDefaultCalendarId: state.taskColorDefaultCalendarId,
                    userDefaultCalendarArgb: state.taskColorDefaultCalendarArgb,
                    calendarGroups: calendarGroups,
                  );
                  final selectedEvent = state.selectedEvent;
                  final selectedDay = state.selectedDay;
                  final showPanel = state.isCreateEventOpen ||
                      selectedEvent != null ||
                      selectedDay != null;
                  final editingEventDetail =
                      selectedEvent != null && !state.isCreateEventOpen;

                  Widget calendarGrid(
                    BuildContext gridContext, {
                    required bool guardCreate,
                  }) {
                    final calendarBloc = gridContext.read<CalendarBloc>();
                    Widget view;
                    switch (state.viewMode) {
                      case CalendarViewMode.week:
                        final allDayPreview = _allDayCreatePreviewRange(state);
                        final allDayPreviewStart = allDayPreview.start;
                        final allDayPreviewEnd = allDayPreview.end;
                        final liveTimedPreview = state.isCreateEventOpen &&
                            state.createEventPreviewStartLocal != null &&
                            state.createEventPreviewEndLocal != null &&
                            !state.createEventPreviewIsAllDay;
                        final hasAnyAllDayPreview = allDayPreviewStart != null;
                        final hasAnyTimedPreview = liveTimedPreview ||
                            (!state.createEventAllDay &&
                                !state.createEventPreviewIsAllDay &&
                                state.createEventSlotStart != null);
                        view = WeekCalendarView(
                          anchorDate: state.anchorDate,
                          now: state.now,
                          displayLocation: location,
                          weekStartsOn: weekStartsOn,
                          timeFormat: timeFormat,
                          selectedDay: selectedDay,
                          selectedEventKey: selectedEvent == null
                              ? null
                              : calendarUiKey(selectedEvent),
                          events: eventsForWeek(
                            state.anchorDate,
                            allEvents,
                            location,
                            weekStartsOn,
                          ),
                          createPreviewRangeStart: allDayPreviewStart,
                          createPreviewRangeEnd: allDayPreviewEnd,
                          createPreviewAccent: hasAnyAllDayPreview
                              ? _createEventPreviewAccent(context, state)
                              : null,
                          createPreviewSlotStart: !liveTimedPreview &&
                                  !state.createEventAllDay &&
                                  !state.createEventPreviewIsAllDay &&
                                  state.createEventSlotStart != null
                              ? state.createEventSlotStart
                              : null,
                          createPreviewTimedStart: liveTimedPreview
                              ? state.createEventPreviewStartLocal
                              : null,
                          createPreviewTimedEnd: liveTimedPreview
                              ? state.createEventPreviewEndLocal
                              : null,
                          createPreviewTimedAccent: hasAnyTimedPreview
                              ? _createEventPreviewAccent(context, state)
                              : null,
                          onEmptyAllDayTap: (day) =>
                              _scheduleOpenCreateAfterOptionalGuard(
                            gridContext,
                            guard: guardCreate,
                            openCreate: () => calendarBloc.add(
                              CalendarBlocEvent.createEventForDayRequested(
                                day,
                              ),
                            ),
                          ),
                          onEmptyTimedSlotTap: (day, hour) =>
                              _scheduleOpenCreateAfterOptionalGuard(
                            gridContext,
                            guard: guardCreate,
                            openCreate: () => calendarBloc.add(
                              CalendarBlocEvent.createEventForSlotRequested(
                                DateTime(
                                  day.year,
                                  day.month,
                                  day.day,
                                  hour,
                                ),
                              ),
                            ),
                          ),
                          onTimedEventDrop: (updatedEvent, previousOccurrence) {
                            if (previousOccurrence.isHoliday) return;
                            final payload = eventUpdatePayloadAfterDrag(
                              eventEditRevertBaseline:
                                  state.eventEditRevertBaseline,
                              selectedEvent: state.selectedEvent,
                              updatedAfterDrag: updatedEvent,
                              previousOccurrenceFromGrid: previousOccurrence,
                            );
                            calendarBloc.add(
                              CalendarBlocEvent.eventUpdateRequested(
                                payload,
                                recurrenceScope: previousOccurrence.isRecurring
                                    ? RecurrenceUpdateScope.thisOnly
                                    : null,
                                occurrenceStartUtc:
                                    previousOccurrence.isRecurring
                                        ? previousOccurrence.startUtc
                                        : null,
                                previousOccurrenceForOptimisticUpdate:
                                    previousOccurrence,
                              ),
                            );
                          },
                          onEventTap: (event) {
                            if (event.isHoliday) return;
                            unawaited(
                              selectCalendarEventWithUnsavedGuard(
                                gridContext,
                                event,
                              ),
                            );
                          },
                          onDayTap: (day) => unawaited(
                            selectDayWithUnsavedGuard(gridContext, day),
                          ),
                          drawingDays: state.drawingDays,
                          userTasks: visibleUserTasks,
                        );
                      case CalendarViewMode.month:
                        final monthPreview = _monthCreatePreviewRange(state);
                        final hasAnyMonthPreview = monthPreview.start != null;
                        view = MonthCalendarView(
                          anchorDate: state.anchorDate,
                          now: state.now,
                          location: location,
                          weekStartsOn: weekStartsOn,
                          selectedDay: selectedDay,
                          selectedEventKey: selectedEvent == null
                              ? null
                              : calendarUiKey(selectedEvent),
                          events: eventsForMonth(
                            state.anchorDate,
                            allEvents,
                            location,
                            weekStartsOn,
                          ),
                          createPreviewRangeStart: monthPreview.start,
                          createPreviewRangeEnd: monthPreview.end,
                          createPreviewAccent: hasAnyMonthPreview
                              ? _createEventPreviewAccent(context, state)
                              : null,
                          onEventTap: (event) {
                            if (event.isHoliday) return;
                            unawaited(
                              selectCalendarEventWithUnsavedGuard(
                                gridContext,
                                event,
                              ),
                            );
                          },
                          onEventDrop: (updatedEvent, previousOccurrence) {
                            if (previousOccurrence.isHoliday) return;
                            final payload = eventUpdatePayloadAfterDrag(
                              eventEditRevertBaseline:
                                  state.eventEditRevertBaseline,
                              selectedEvent: state.selectedEvent,
                              updatedAfterDrag: updatedEvent,
                              previousOccurrenceFromGrid: previousOccurrence,
                            );
                            calendarBloc.add(
                              CalendarBlocEvent.eventUpdateRequested(
                                payload,
                                recurrenceScope: previousOccurrence.isRecurring
                                    ? RecurrenceUpdateScope.thisOnly
                                    : null,
                                occurrenceStartUtc:
                                    previousOccurrence.isRecurring
                                        ? previousOccurrence.startUtc
                                        : null,
                                previousOccurrenceForOptimisticUpdate:
                                    previousOccurrence,
                              ),
                            );
                          },
                          onDayTap: (DateTime day) => unawaited(
                            selectDayWithUnsavedGuard(gridContext, day),
                          ),
                          onEmptyDayTap: (DateTime day) =>
                              _scheduleOpenCreateAfterOptionalGuard(
                            gridContext,
                            guard: guardCreate,
                            openCreate: () => calendarBloc.add(
                              CalendarBlocEvent.createEventForDayRequested(
                                day,
                              ),
                            ),
                          ),
                          drawingDays: state.drawingDays,
                          userTasks: visibleUserTasks,
                        );
                      case CalendarViewMode.year:
                        view = YearCalendarView(
                          anchorDate: state.anchorDate,
                          now: state.now,
                          selectedDay: selectedDay,
                          location: location,
                          weekStartsOn: weekStartsOn,
                          events: allEvents,
                          onDayTap: (DateTime day) => unawaited(
                            selectDayWithUnsavedGuard(gridContext, day),
                          ),
                        );
                    }

                    return Padding(
                      padding: EdgeInsets.only(
                        right: showPanel ? 16 : 24,
                        top: 16,
                        bottom: 16,
                      ),
                      child: state.eventsStatus == LoadingStatus.error
                          ? TryAgainWidget(
                              failure: state.eventsFailure,
                              onPressed: () => calendarBloc.add(
                                const CalendarBlocEvent.eventsLoadRequested(),
                              ),
                              title: gridContext.l10n.calendarEventsLoadFailure,
                            )
                          : view,
                    );
                  }

                  if (!showPanel) {
                    return Column(
                      children: [
                        24.spaceH,
                        CalendarToolbar(
                          onFilterPressed: () =>
                              showCalendarColorFilterDialog(context),
                        ),
                        Expanded(
                          child: calendarGrid(context, guardCreate: false),
                        ),
                      ],
                    );
                  }

                  final dayForPanel = state.selectedDay;
                  final dayEvents = dayForPanel == null
                      ? const <CalendarUiEvent>[]
                      : eventsForDay(dayForPanel, allEvents, location);
                  final dayPanelTasks = dayForPanel == null
                      ? const <TaskItem>[]
                      : tasksPlannedOnLocalDay(visibleUserTasks, dayForPanel);

                  Widget sidePanel(BuildContext panelContext) {
                    final panelCalendarBloc = panelContext.read<CalendarBloc>();
                    return AnimatedPadding(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      padding: EdgeInsets.only(
                        top: 24,
                        bottom:
                            16 + MediaQuery.viewInsetsOf(panelContext).bottom,
                      ),
                      child: PrimaryScrollController.none(
                        child: state.isCreateEventOpen
                            ? CreateEventPanel(
                                localeTag: localeTag,
                                onClose: () => panelCalendarBloc.add(
                                  const CalendarBlocEvent
                                      .createEventDismissed(),
                                ),
                              )
                            : state.selectedEvent != null
                                ? EventDetailPanel(
                                    event: state.eventEditRevertBaseline ??
                                        state.selectedEvent!,
                                    localeTag: localeTag,
                                    onClose: () => panelCalendarBloc.add(
                                      const CalendarBlocEvent
                                          .selectionCleared(),
                                    ),
                                  )
                                : DayDetailPanel(
                                    day: dayForPanel!,
                                    events: dayEvents,
                                    dayTasks: dayPanelTasks,
                                    localeTag: localeTag,
                                    timeFormat: timeFormat,
                                    onClose: () => panelCalendarBloc.add(
                                      const CalendarBlocEvent
                                          .selectionCleared(),
                                    ),
                                    onEventTap: (event) {
                                      if (event.isHoliday) return;
                                      unawaited(
                                        selectCalendarEventWithUnsavedGuard(
                                          panelContext,
                                          event,
                                        ),
                                      );
                                    },
                                    onEmptySlotTap: (day, hour) =>
                                        _scheduleOpenCreateAfterOptionalGuard(
                                      panelContext,
                                      openCreate: () => panelCalendarBloc.add(
                                        CalendarBlocEvent
                                            .createEventForSlotRequested(
                                          DateTime(
                                            day.year,
                                            day.month,
                                            day.day,
                                            hour,
                                          ),
                                        ),
                                      ),
                                    ),
                                    onTaskCompletionToggle: (id) =>
                                        panelCalendarBloc.add(
                                      CalendarBlocEvent
                                          .userTaskCompletionToggled(
                                        id,
                                        occurrenceDateIso: taskLocalDateToIso(
                                          dayForPanel,
                                        ),
                                      ),
                                    ),
                                    onDrawingStatusChanged: (
                                      day, {
                                      required bool isEdited,
                                    }) =>
                                        panelCalendarBloc.add(
                                      CalendarBlocEvent.drawingStatusUpdated(
                                        day,
                                        isEdited: isEdited,
                                      ),
                                    ),
                                  ),
                      ),
                    );
                  }

                  Widget layoutFor(
                    BuildContext layoutContext, {
                    required Widget calendarArea,
                    required Widget panel,
                    required Future<void> Function()? toolbarCreate,
                  }) {
                    if (isWide) {
                      final layoutWidth = MediaQuery.sizeOf(
                        layoutContext,
                      ).width;
                      final panelWidth = layoutWidth * 0.30;
                      final toolbarAvailableWidth =
                          layoutWidth - panelWidth - 16;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                const SizedBox(height: 24),
                                CalendarToolbar(
                                  availableWidthForCompactCheck:
                                      toolbarAvailableWidth,
                                  onCreatePressed: toolbarCreate,
                                  onFilterPressed: () =>
                                      showCalendarColorFilterDialog(
                                    layoutContext,
                                  ),
                                ),
                                Expanded(child: calendarArea),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(width: panelWidth, child: panel),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        CalendarToolbar(
                          onCreatePressed: toolbarCreate,
                          onFilterPressed: () =>
                              showCalendarColorFilterDialog(layoutContext),
                        ),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: calendarArea),
                              SizedBox(
                                width: MediaQuery.sizeOf(layoutContext).width *
                                    0.35,
                                child: panel,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  if (editingEventDetail) {
                    final baseline =
                        state.eventEditRevertBaseline ?? state.selectedEvent!;
                    // Key must stay stable while editing: [selectedEvent] changes on every
                    // live preview (e.g. all-day toggles → different startUtc) and would
                    // recreate [EventDetailBloc] from baseline, resetting the form UI.
                    return BlocProvider(
                      key: ValueKey(calendarUiKey(baseline)),
                      create: (_) =>
                          GetIt.I.get<EventDetailBloc>(param1: baseline),
                      child: EventDetailBlocCoordinator(
                        child: Builder(
                          builder: (innerContext) {
                            return layoutFor(
                              innerContext,
                              calendarArea: calendarGrid(
                                innerContext,
                                guardCreate: true,
                              ),
                              panel: sidePanel(innerContext),
                              toolbarCreate: () =>
                                  _openCreateAfterOptionalGuard(
                                innerContext,
                                guard: true,
                                openCreate: () =>
                                    innerContext.read<CalendarBloc>().add(
                                          const CalendarBlocEvent
                                              .createEventRequested(),
                                        ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }

                  return layoutFor(
                    context,
                    calendarArea: calendarGrid(context, guardCreate: false),
                    panel: sidePanel(context),
                    toolbarCreate: null,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

List<CalendarUiEvent> _applyCalendarFilters(
  List<CalendarUiEvent> events, {
  required Set<String> hiddenCalendarIds,
  required List<CalendarGroup> calendarGroups,
}) {
  if (hiddenCalendarIds.isEmpty) return events;
  final hiddenFallbackColorArgbs = calendarGroups.isEmpty
      ? hiddenCalendarIds
          .where(TaskSectionIds.calendarOrder.contains)
          .map(taskCalendarFilterArgb)
          .toSet()
      : const <int>{};
  return events.where((e) {
    if (hiddenCalendarIds.contains(e.calendarId)) return false;
    if (hiddenFallbackColorArgbs.isEmpty) return true;
    return !hiddenFallbackColorArgbs.contains(
      (e.color ?? amber).toARGB32(),
    );
  }).toList(growable: false);
}
