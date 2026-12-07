import 'dart:math' show max;

import 'dep_570.dart';
import 'dep_525.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

part 'dep_571.dart';
part 'dep_572.dart';
part 'dep_573.dart';

@injectable
class DiscoverCategoryDetailBloc
    extends SafeBloc<DiscoverCategoryDetailEvent, DiscoverCategoryDetailState> {
  DiscoverCategoryDetailBloc(
    this.repository,
  ) : super(
          const DiscoverCategoryDetailState(
            items: [],
            query: '',
            hasMore: true,
          ),
        ) {
    on<_Started>(_onStarted);
    on<_Clear>(_onClear);
    on<_Search>(
      _onSearch,
      transformer: (events, mapper) =>
          events.debounce(const Duration(milliseconds: 500)).switchMap(mapper),
    );
    on<_LoadMore>(_onLoadMore);
    on<_FollowCourse>(_onFollowCourse);
    on<_SyncCourseStatus>(_onSyncCourseStatus);
  }
  final CategoryDetailRepository repository;
  int? initItemsLength;

  int _requestId = 0;

  Future<void> _onStarted(
    _Started event,
    Emitter<DiscoverCategoryDetailState> emit,
  ) async =>
      _loadAll(emit, ++_requestId, event.categoryId, event.itemId);

  Future<void> _onClear(
    _Clear event,
    Emitter<DiscoverCategoryDetailState> emit,
  ) async =>
      _loadAll(emit, ++_requestId, event.categoryId, event.itemId);

  Future<void> _loadAll(
    Emitter<DiscoverCategoryDetailState> emit,
    int requestId,
    String categoryId,
    String itemId,
  ) async {
    emit(
      state.copyWith(
        loadingStatus: LoadingStatus.loading,
      ),
    );

    final result = await repository.fetchItems(
      categoryId: categoryId,
      itemId: itemId,
      offset: 0,
    );
    if (requestId != _requestId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(failure: failure, loadingStatus: LoadingStatus.error),
      ),
      (items) {
        initItemsLength = items.length;
        emit(
          state.copyWith(
            items: items,
            query: '',
            hasMore: items.length > 5 && (initItemsLength ?? 0) > items.length,
            loadingStatus: LoadingStatus.loaded,
          ),
        );
      },
    );
  }

  Future<void> _onLoadMore(
    _LoadMore event,
    Emitter<DiscoverCategoryDetailState> emit,
  ) async {
    if (state.loadingStatus == LoadingStatus.loading || !state.hasMore) return;
    emit(state.copyWith(loadingStatus: LoadingStatus.loading));
    final result = await repository.fetchItems(
      categoryId: event.categoryId,
      itemId: event.itemId,
      offset: state.items.length,
    );
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (items) {
        emit(
          state.copyWith(
            items: [...state.items, ...items],
            hasMore: items.length > 5 && (initItemsLength ?? 0) > items.length,
            loadingStatus: LoadingStatus.loaded,
          ),
        );
      },
    );
  }

  Future<void> _onSearch(
    _Search event,
    Emitter<DiscoverCategoryDetailState> emit,
  ) async {
    final requestId = ++_requestId;
    final trimmedQuery = event.query.trim();

    if (trimmedQuery.isEmpty) {
      add(_Started(categoryId: event.categoryId, itemId: event.itemId));
      return;
    }

    emit(state.copyWith(loadingStatus: LoadingStatus.loading));

    final result = await repository.searchItems(
      trimmedQuery,
      categoryId: event.categoryId,
      itemId: event.itemId,
      offset: 0,
    );
    if (requestId != _requestId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(failure: failure, loadingStatus: LoadingStatus.error),
      ),
      (items) {
        initItemsLength = items.length;
        emit(
          state.copyWith(
            items: items,
            query: trimmedQuery,
            hasMore: items.length > 5 && (initItemsLength ?? 0) > items.length,
            loadingStatus: LoadingStatus.loaded,
          ),
        );
      },
    );
  }

  Future<void> _onFollowCourse(
    _FollowCourse event,
    Emitter<DiscoverCategoryDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        items: state.items.map((e) {
          if (e.id == event.deckId) {
            final currentIsFollowing =
                e.metadata?['November uni'] == true || e.isFollowing;
            final nextIsFollowing = !currentIsFollowing;
            return e.copyWith(
              isFollowing: nextIsFollowing,
              metadata: {
                ...?e.metadata,
                'November uni': nextIsFollowing,
                'Juliet quebec ': max(
                  0,
                  (int.tryParse(
                            e.metadata?['Juliet quebec '].toString() ?? '',
                          ) ??
                          0) +
                      (nextIsFollowing ? 1 : -1),
                ),
              },
            );
          }
          return e;
        }).toList(),
      ),
    );
  }

  void _onSyncCourseStatus(
    _SyncCourseStatus event,
    Emitter<DiscoverCategoryDetailState> emit,
  ) {
    emit(
      state.copyWith(
        items: state.items.map((e) {
          if (e.id == event.deckId) {
            return e.copyWith(
              isFollowing: event.isFollowing,
              metadata: {
                ...?e.metadata,
                'November uni': event.isFollowing,
                'Juliet quebec ': max(
                  0,
                  (int.tryParse(
                            e.metadata?['Juliet quebec '].toString() ?? '',
                          ) ??
                          0) +
                      (event.isFollowing ? 1 : -1),
                ),
              },
            );
          }
          return e;
        }).toList(),
      ),
    );
  }
}
