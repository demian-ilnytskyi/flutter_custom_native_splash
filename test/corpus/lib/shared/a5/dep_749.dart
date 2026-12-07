import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DashboardCalendarDataBloc
    extends SafeBloc<DashboardCalendarDataEvent, DashboardCalendarDataState> {
  DashboardCalendarDataBloc({
    required CalendarRepository calendarRepository,
    required UserRepository userRepository,
    required AppClockRepository appClockRepository,
    required CalendarSessionRepository calendarSessionRepository,
  }) : _calendarRepository = calendarRepository,
       _userRepository = userRepository,
       _appClockRepository = appClockRepository,
       _calendarSessionRepository = calendarSessionRepository,
       super(
         DashboardCalendarDataState.initial(
           now: appClockRepository.currentLocal,
         ),
       ) {
    on<_LoadRequested>(_onLoadRequested);
    on<_DayChanged>(_onDayChanged);
    add(const DashboardCalendarDataEvent.loadRequested());
    _dayChangesSubscription = _appClockRepository.dayChanges.listen((now) {
      add(DashboardCalendarDataEvent.dayChanged(now));
    });
    _sessionEventsSubscription = _calendarSessionRepository.sessionEventsUpdated
        .listen((_) {
      add(const DashboardCalendarDataEvent.loadRequested());
    });
  }

  final CalendarRepository _calendarRepository;
  final UserRepository _userRepository;
  final AppClockRepository _appClockRepository;
  final CalendarSessionRepository _calendarSessionRepository;
  StreamSubscription<DateTime>? _dayChangesSubscription;
  StreamSubscription<void>? _sessionEventsSubscription;

  void _onDayChanged(
    _DayChanged event,
    Emitter<DashboardCalendarDataState> emit,
  ) {
    emit(state.copyWith(now: event.now));
    add(const DashboardCalendarDataEvent.loadRequested());
  }

  Future<void> _onLoadRequested(
    _LoadRequested event,
    Emitter<DashboardCalendarDataState> emit,
  ) async {
    final user = _userRepository.currentUser;
    final now = _appClockRepository.currentLocal;

    if (user.isEmpty) {
      emit(
        state.copyWith(
          eventsStatus: LoadingStatus.loaded,
          events: const [],
          now: now,
          eventsFailure: null,
        ),
      );
      return;
    }

    final setting = _userRepository.currentUserSetting;
    final location = TimeZoneState.toLocation(setting.timezone);
    final (startUtc, endUtc) = calendarEventsFetchRangeUtc(
      anchorLocal: now,
      location: location,
      weekStartsOn: setting.startOfWeek,
      pastDays: DashboardConstants.dashboardCalendarPastDays,
      futureDays: DashboardConstants.dashboardCalendarFutureDays,
      extendToVisibleMonthGrid: true,
    );

    emit(
      state.copyWith(
        eventsStatus: state.events.isEmpty
            ? LoadingStatus.loading
            : LoadingStatus.loaded,
        now: now,
        eventsFailure: null,
      ),
    );

    final hiddenIds = _calendarSessionRepository.hiddenCalendarIds;
    final sessionCoversRange = _calendarSessionRepository.storedRangeCovers(
      startUtc: startUtc,
      endUtc: endUtc,
    );
    final cached = sessionCoversRange
        ? _calendarSessionRepository.contentIfMatching(
              userId: user.id,
              startUtc: startUtc,
              endUtc: endUtc,
            ) ??
            _calendarSessionRepository.contentForUser(userId: user.id)
        : null;
    if (cached != null) {
      final rangeEvents = calendarEventsOverlappingUtcRange(
        cached.events,
        startUtc,
        endUtc,
        location,
      );
      emit(
        state.copyWith(
          eventsStatus: LoadingStatus.loaded,
          events: filterEventsByHiddenCalendarIds(rangeEvents, hiddenIds),
          now: now,
        ),
      );
      return;
    }

    final groupsResult = await _calendarRepository.listCalendarGroups();
    final calendarGroups = groupsResult.fold(
      (_) => const <CalendarGroup>[],
      (groups) => groups,
    );

    final result = await _calendarRepository.listEventsForUser(
      startUtc: startUtc,
      endUtc: endUtc,
      hiddenCalendarIds: hiddenIds,
      includeHolidays: setting.enabledHolidayTypes.isNotEmpty,
      langCode: setting.language.toLanguageTag(),
      setting: setting,
    );

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            eventsStatus: LoadingStatus.error,
            eventsFailure: failure,
            now: now,
          ),
        );
      },
      (rawEvents) async {
        final expanded = await expandRecurringEvents(
          rawEvents,
          startUtc,
          endUtc,
          calendarGroups: calendarGroups,
          location: location,
        );
        emit(
          state.copyWith(
            eventsStatus: LoadingStatus.loaded,
            events: expanded,
            now: now,
            eventsFailure: null,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    unawaited(_dayChangesSubscription?.cancel());
    unawaited(_sessionEventsSubscription?.cancel());
    return super.close();
  }
}
