import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DashboardTasksDataBloc
    extends SafeBloc<DashboardTasksDataEvent, DashboardTasksDataState> {
  DashboardTasksDataBloc({
    required TasksRepository tasksRepository,
    required TaskFiltersRepository taskFiltersRepository,
    required CalendarRepository calendarRepository,
    required UserRepository userRepository,
    required AppClockRepository appClockRepository,
  }) : _tasksRepository = tasksRepository,
       _taskFiltersRepository = taskFiltersRepository,
       _calendarRepository = calendarRepository,
       _userRepository = userRepository,
       _appClockRepository = appClockRepository,
       super(
         DashboardTasksDataState.initial(now: appClockRepository.currentLocal),
       ) {
    on<_LoadRequested>(_onLoadRequested);
    on<_DayChanged>(_onDayChanged);
    add(const DashboardTasksDataEvent.loadRequested());
    _dayChangesSubscription = _appClockRepository.dayChanges.listen((now) {
      add(DashboardTasksDataEvent.dayChanged(now));
    });
    _cacheUpdatedSubscription = _tasksRepository.cacheUpdated.listen((_) {
      add(const DashboardTasksDataEvent.loadRequested());
    });
  }

  final TasksRepository _tasksRepository;
  final TaskFiltersRepository _taskFiltersRepository;
  final CalendarRepository _calendarRepository;
  final UserRepository _userRepository;
  final AppClockRepository _appClockRepository;
  StreamSubscription<DateTime>? _dayChangesSubscription;
  StreamSubscription<void>? _cacheUpdatedSubscription;
  List<CalendarGroup> _calendarGroups = const [];

  void _onDayChanged(_DayChanged event, Emitter<DashboardTasksDataState> emit) {
    emit(state.copyWith(now: event.now));
    add(const DashboardTasksDataEvent.loadRequested());
  }

  Future<void> _onLoadRequested(
    _LoadRequested event,
    Emitter<DashboardTasksDataState> emit,
  ) async {
    final user = _userRepository.currentUser;
    final now = _appClockRepository.currentLocal;
    final filters = _taskFiltersRepository.load();

    if (user.isEmpty) {
      emit(
        state.copyWith(
          tasksStatus: LoadingStatus.loaded,
          tasks: const [],
          now: now,
          tasksFailure: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        tasksStatus: state.tasks.isEmpty
            ? LoadingStatus.loading
            : LoadingStatus.loaded,
        now: now,
        tasksFailure: null,
      ),
    );

    final meta = await loadTaskCalendarColorMeta(
      calendarRepository: _calendarRepository,
      userRepository: _userRepository,
      currentDefaultCalendarId: state.defaultCalendarId,
    );
    _calendarGroups = meta.calendarGroups;
    if (meta.defaultCalendarId != null && state.defaultCalendarId == null) {
      emit(
        state.copyWith(
          defaultCalendarId: meta.defaultCalendarId,
          defaultCalendarColorArgb: meta.defaultCalendarColorArgb,
        ),
      );
    }

    final cached = _tasksRepository.getCachedTasks(
      user.id,
      includeCompleted: filters.showCompletedTasks,
      priorityFilter: filters.priorityFilter,
    );
    if (cached != null) {
      emit(
        state.copyWith(
          tasksStatus: LoadingStatus.loaded,
          tasks: patchTasksWithCalendarColors(
            cached,
            defaultCalendarId:
                state.defaultCalendarId ?? meta.defaultCalendarId,
            defaultCalendarColorArgb:
                state.defaultCalendarColorArgb ?? meta.defaultCalendarColorArgb,
            calendarGroups: _calendarGroups,
          ),
          now: now,
          showCompletedTasks: filters.showCompletedTasks,
          priorityFilter: filters.priorityFilter,
        ),
      );
      return;
    }

    final result = await _tasksRepository.listTasks(
      includeCompleted: filters.showCompletedTasks,
      priorityFilter: filters.priorityFilter,
    );

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            tasksStatus: LoadingStatus.error,
            tasksFailure: failure,
            now: now,
          ),
        );
      },
      (list) async {
        _tasksRepository.cacheTasks(
          user.id,
          list,
          includeCompleted: filters.showCompletedTasks,
          priorityFilter: filters.priorityFilter,
        );
        emit(
          state.copyWith(
            tasksStatus: LoadingStatus.loaded,
            tasks: patchTasksWithCalendarColors(
              list,
              defaultCalendarId:
                  state.defaultCalendarId ?? meta.defaultCalendarId,
              defaultCalendarColorArgb:
                  state.defaultCalendarColorArgb ??
                  meta.defaultCalendarColorArgb,
              calendarGroups: _calendarGroups,
            ),
            now: now,
            tasksFailure: null,
            showCompletedTasks: filters.showCompletedTasks,
            priorityFilter: filters.priorityFilter,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    unawaited(_dayChangesSubscription?.cancel());
    unawaited(_cacheUpdatedSubscription?.cancel());
    return super.close();
  }
}
