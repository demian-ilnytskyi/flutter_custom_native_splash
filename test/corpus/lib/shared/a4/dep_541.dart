import 'dart:async';
import 'dart:math' show max;

import 'dep_542.dart';
import 'dep_543.dart';
import 'dep_525.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'dep_544.dart';
part 'dep_545.dart';
part 'dep_546.dart';

@injectable
class DeckDetailBloc extends SafeBloc<DeckDetailEvent, DeckDetailState> {
  DeckDetailBloc(
    this._homeRepository,
  ) : super(const DeckDetailState(course: null)) {
    on<_DeckDetailStarted>(_onStarted);
    on<_DeckDetailFollowRequested>(_onFollowRequested);
    on<_DeckDetailDelete>(_onDelete);
  }

  final HomeRepository _homeRepository;

  Future<void> _onStarted(
    _DeckDetailStarted event,
    Emitter<DeckDetailState> emit,
  ) async {
    if (event.deckId == null) {
      emit(state.copyWith(status: LoadingStatus.loaded));
      return;
    }
    emit(state.copyWith(status: LoadingStatus.loading));
    final result = await _homeRepository.getDeckDetails(event.deckId!);
    result.fold(
      (failure) => emit(
        state.copyWith(failure: failure, status: LoadingStatus.error),
      ),
      (course) => emit(
        state.copyWith(
          course: course?.copyWith(
            color: event.color == null
                ? course.color
                : const ColorConverter().fromJson(event.color!),
          ),
          status: LoadingStatus.loaded,
        ),
      ),
    );
  }

  Future<void> _onFollowRequested(
    _DeckDetailFollowRequested event,
    Emitter<DeckDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        course: state.course?.copyWith(
          isFollowing: event.isFollowing,
          studentsCount: max(
            event.isFollowing
                ? (state.course?.studentsCount ?? 0) + 1
                : (state.course?.studentsCount ?? 0) - 1,
            0,
          ),
        ),
      ),
    );
  }

  Future<void> _onDelete(
    _DeckDetailDelete event,
    Emitter<DeckDetailState> emit,
  ) async {
    final deckId = state.course?.id;
    if (deckId == null) return;

    emit(state.copyWith(isDeleting: true, isDeletedSuccess: false));
    final result = await _homeRepository.deleteDeck(deckId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          failure: failure,
          isDeleting: false,
          isDeletedSuccess: false,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isDeleting: false,
          isDeletedSuccess: true,
        ),
      ),
    );
  }
}
