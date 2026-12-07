import 'dart:async';

import 'dep_555.dart';
import 'dep_525.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

part 'dep_565.dart';
part 'dep_566.dart';
part 'dep_567.dart';

@injectable
class DiscoverCategoryBloc
    extends SafeBloc<DiscoverCategoryEvent, DiscoverCategoryState> {
  DiscoverCategoryBloc({required this.repository})
      : super(const DiscoverCategoryState()) {
    on<_DiscoverCategoryStarted>(_onStarted);
    on<_DiscoverCategoryClear>(_onClear);
    on<_DiscoverCategoryLoadMore>(_onLoadMore);
    on<_DiscoverCategorySearch>(
      _onSearch,
      transformer: (events, mapper) =>
          events.debounce(const Duration(milliseconds: 500)).switchMap(mapper),
    );
  }

  final DiscoverRepository repository;
  String _query = '';
  int? initLoadingLength;

  Future<void> _onStarted(
    _DiscoverCategoryStarted event,
    Emitter<DiscoverCategoryState> emit,
  ) async {
    await _loadCategoryData(event.categoryId, emit);
  }

  Future<void> _onClear(
    _DiscoverCategoryClear event,
    Emitter<DiscoverCategoryState> emit,
  ) async {
    if (_query.isEmpty) {
      return;
    }
    _query = '';
    emit(state.copyWith(items: []));
    add(DiscoverCategoryEvent.started(event.categoryId));
  }

  Future<void> _onSearch(
    _DiscoverCategorySearch event,
    Emitter<DiscoverCategoryState> emit,
  ) async {
    final trimmedQuery = event.query.trim().toLowerCase();
    if (_query == trimmedQuery) {
      return;
    }
    _query = trimmedQuery;
    emit(state.copyWith(items: []));
    add(
      DiscoverCategoryEvent.started(
        event.categoryId,
      ),
    );
  }

  Future<void> _loadCategoryData(
    String categoryId,
    Emitter<DiscoverCategoryState> emit,
  ) async {
    emit(state.copyWith(status: LoadingStatus.loading));

    final result = await repository.fetchCategoryItems(
      categoryId: categoryId,
      query: _query,
      offset: 0,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(failure: failure, status: LoadingStatus.error)),
      (items) {
        initLoadingLength = items.length;
        emit(
          state.copyWith(
            items: items,
            status: LoadingStatus.loaded,
            hasMore: items.length > 5,
          ),
        );
      },
    );
  }

  Future<void> _onLoadMore(
    _DiscoverCategoryLoadMore event,
    Emitter<DiscoverCategoryState> emit,
  ) async {
    if (state.status == LoadingStatus.loading || !state.hasMore) {
      return;
    }
    emit(state.copyWith(status: LoadingStatus.loading));

    final result = await repository.fetchCategoryItems(
      categoryId: event.categoryId,
      query: _query,
      offset: state.items.length,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(failure: failure, status: LoadingStatus.error)),
      (items) {
        emit(
          state.copyWith(
            items: [...state.items, ...items],
            status: LoadingStatus.loaded,
            hasMore: items.length >= (initLoadingLength ?? 1),
          ),
        );
      },
    );
  }
}
