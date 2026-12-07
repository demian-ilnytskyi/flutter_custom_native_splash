import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class CalendarBloc extends SafeBloc<CalendarEvent, CalendarState> {
  CalendarBloc({required ICardsRepository cardsRepository})
      : _cardsRepository = cardsRepository,
        super(
          CalendarState(
            displayedMonth: DateTime(
              DateTime.now().year,
              DateTime.now().month,
            ),
          ),
        ) {
    on<_Started>(_onStarted);
    on<_MonthChanged>(
      _onMonthChanged,
      transformer: (events, mapper) =>
          events.debounce(const Duration(milliseconds: 800)).switchMap(mapper),
    );
    on<_DaySelected>(_onDaySelected);
    on<_Retry>(_onRetry);
    on<_Refresh>(_onRefresh);

    _cardScheduleChangedSub = _cardsRepository.cardScheduleChanged.listen(
      (_) => add(const CalendarEvent.refresh()),
    );
    _cardDeletedSub = _cardsRepository.cardDeleted.listen(
      (_) => add(const CalendarEvent.refresh()),
    );
  }

  final ICardsRepository _cardsRepository;
  late final StreamSubscription<CardModel> _cardScheduleChangedSub;
  late final StreamSubscription<int> _cardDeletedSub;

  Future<void> _onStarted(
    _Started event,
    Emitter<CalendarState> emit,
  ) async {
    final now = DateTime.now();
    emit(state.copyWith(selectedDay: DateTime(now.year, now.month, now.day)));
    await _loadMonth(emit, state.displayedMonth);
  }

  Future<void> _onMonthChanged(
    _MonthChanged event,
    Emitter<CalendarState> emit,
  ) async {
    final month = DateTime(event.month.year, event.month.month);
    emit(
      state.copyWith(
        displayedMonth: month,
        selectedDayCards: [],
        monthCards: [],
      ),
    );
    await _loadMonth(emit, month);
  }

  void _onDaySelected(
    _DaySelected event,
    Emitter<CalendarState> emit,
  ) {
    final day = event.day;
    if (day == null) {
      emit(state.copyWith(selectedDay: null, selectedDayCards: []));
      return;
    }
    final dayCards = state.monthCards
        .where(
          (c) =>
              c.actionDate != null &&
              c.actionDate!.year == day.year &&
              c.actionDate!.month == day.month &&
              c.actionDate!.day == day.day,
        )
        .toList();
    emit(state.copyWith(selectedDay: day, selectedDayCards: dayCards));
  }

  Future<void> _onRetry(
    _Retry event,
    Emitter<CalendarState> emit,
  ) async {
    await _loadMonth(emit, state.displayedMonth);
  }

  Future<void> _onRefresh(
    _Refresh event,
    Emitter<CalendarState> emit,
  ) async {
    if (state.status == CalendarStatus.initial) return;
    await _loadMonth(emit, state.displayedMonth, silent: true);
  }

  @override
  Future<void> close() {
    _cardScheduleChangedSub.cancel();
    _cardDeletedSub.cancel();
    return super.close();
  }

  Future<void> _loadMonth(
    Emitter<CalendarState> emit,
    DateTime month, {
    bool silent = false,
  }) async {
    if (state.displayedMonth != month) return;
    if (!silent) {
      emit(state.copyWith(status: CalendarStatus.loading, failure: null));
    }
    final startDate = DateTime(month.year, month.month);
    final endDate = DateTime(month.year, month.month + 1);
    final result = await _cardsRepository.getCalendarCards(
      startDate: startDate,
      endDate: endDate,
    );
    if (state.displayedMonth != month) return;

    result.fold(
      (failure) {
        if (!silent) {
          emit(
            state.copyWith(status: CalendarStatus.error, failure: failure),
          );
        }
      },
      (cards) {
        final selected = state.selectedDay;
        final dayCards = selected != null
            ? cards
                .where(
                  (c) =>
                      c.actionDate != null &&
                      c.actionDate!.year == selected.year &&
                      c.actionDate!.month == selected.month &&
                      c.actionDate!.day == selected.day,
                )
                .toList()
            : <CalendarCardModel>[];
        emit(
          state.copyWith(
            status: CalendarStatus.loaded,
            monthCards: cards,
            selectedDayCards: dayCards,
          ),
        );
      },
    );
  }
}
