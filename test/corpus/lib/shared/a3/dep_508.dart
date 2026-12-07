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
class SearchBloc extends SafeBloc<SearchEvent, SearchState> {
  SearchBloc({
    required ISearchRepository searchRepository,
    required UserStateRepository userStateRepository,
  })  : _searchRepository = searchRepository,
        _userStateRepository = userStateRepository,
        super(const SearchState()) {
    on<_QueryChanged>(
      _onQueryChanged,
      transformer: (events, mapper) =>
          events.debounce(const Duration(milliseconds: 500)).switchMap(mapper),
    );
    on<_LoadMore>(_onLoadMore);
    on<_SortChanged>(_onSortChanged);
    on<_Retry>(_onRetry);
    on<_CardDeleted>(_onCardDeleted);
    on<_Started>(_onStarted);
    on<_CheckVoiceSearch>(_onCheckVoiceSearch);
    on<_RetryVoiceSearch>(_onRetryVoiceSearch);
    on<_DeleteVoiceSearch>(_onDeleteVoiceSearch);
  }

  final ISearchRepository _searchRepository;
  final UserStateRepository _userStateRepository;
  int? _firstLoadCount;

  StreamSubscription<List<ReloadValue>>? _userStateSub;
  StreamSubscription<DateTime>? _voiceSearchTriggerSub;

  Future<void> _onStarted(
    _Started event,
    Emitter<SearchState> emit,
  ) async {
    if (event.isVoiceSearch) {
      emit(
        state.copyWith(
          voiceStatus: VoiceStatus.session,
          cards: [],
          query: '',
          status: SearchStatus.initial,
        ),
      );
      add(const SearchEvent.checkVoiceSearch());
      _userStateSub ??= _userStateRepository.userState.listen(
        (values) {
          if (values.contains(ReloadValue.voiceSearch)) {
            add(const SearchEvent.checkVoiceSearch());
          }
        },
      );
      _voiceSearchTriggerSub ??=
          _searchRepository.voiceSearchStream.listen((_) {
        add(const SearchEvent.started(isVoiceSearch: true));
      });
    }
  }

  Future<void> _onQueryChanged(
    _QueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(
        state.copyWith(
          query: '',
          cards: [],
          hasMore: false,
          status: SearchStatus.initial,
          failure: null,
          queryKeywords: [],
        ),
      );
      return;
    }
    await _search(emit, query: query, sortOrder: state.sortOrder);
  }

  Future<void> _onLoadMore(
    _LoadMore event,
    Emitter<SearchState> emit,
  ) async {
    if (state.status == SearchStatus.loading && state.cards.isNotEmpty) return;
    if (!state.hasMore) return;
    if (state.query.isEmpty && state.queryKeywords.isEmpty) return;

    emit(state.copyWith(status: SearchStatus.loading));

    final keywords = state.queryKeywords.isEmpty
        ? [state.query.trim()]
        : state.queryKeywords;

    final result = await _searchRepository.searchCards(
      query: keywords,
      sortOrder: state.sortOrder,
      offset: state.cards.length,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: SearchStatus.error, failure: failure),
      ),
      (cards) => emit(
        state.copyWith(
          status: SearchStatus.loaded,
          cards: [...state.cards, ...cards],
          hasMore: cards.length >= (_firstLoadCount ?? 1) && cards.length > 8,
        ),
      ),
    );
  }

  Future<void> _onSortChanged(
    _SortChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (state.query.isEmpty && state.queryKeywords.isEmpty) {
      emit(state.copyWith(sortOrder: event.sortOrder));
      return;
    }
    await _search(
      emit,
      query: state.query,
      sortOrder: event.sortOrder,
      queryKeywords: state.queryKeywords,
    );
  }

  Future<void> _onRetry(
    _Retry event,
    Emitter<SearchState> emit,
  ) async {
    await _search(
      emit,
      query: state.query,
      sortOrder: state.sortOrder,
      queryKeywords: state.queryKeywords,
    );
  }

  void _onCardDeleted(_CardDeleted event, Emitter<SearchState> emit) {
    emit(
      state.copyWith(
        cards: state.cards.where((c) => c.id != event.cardId).toList(),
      ),
    );
  }

  Future<void> _onCheckVoiceSearch(
    _CheckVoiceSearch event,
    Emitter<SearchState> emit,
  ) async {
    final wasSession = state.voiceStatus.isSession;
    emit(state.copyWith(voiceStatus: VoiceStatus.polling, voiceKeywords: []));

    final result = await _searchRepository.getLatestVoiceSearch();
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          voiceStatus: VoiceStatus.none,
          failure: failure,
          query: '',
        ),
      ),
      (voiceSearch) async {
        if (voiceSearch == null || voiceSearch.status.isProcessing) {
          final keepPolling = voiceSearch != null || wasSession;
          emit(
            state.copyWith(
              voiceStatus: keepPolling ? VoiceStatus.polling : VoiceStatus.none,
            ),
          );
          return;
        }
        if (voiceSearch.status == VoiceSearchStatus.failed) {
          emit(
            state.copyWith(
              voiceStatus: VoiceStatus.error,
              isVoiceRetryable: voiceSearch.isRetryable,
              voiceSearchId: voiceSearch.id,
              voiceAudioUrl: voiceSearch.audioUrl,
              voiceError: voiceSearch.error,
              failure: SomeFailure.serverError,
              query: '',
            ),
          );
          return;
        }
        // complete/read → surface keywords
        emit(
          state.copyWith(
            voiceStatus: VoiceStatus.none,
            voiceSearchId: voiceSearch.id,
            voiceAudioUrl: voiceSearch.audioUrl,
            voiceKeywords: voiceSearch.queryKeywords,
            queryKeywords: voiceSearch.queryKeywords,
            query: voiceSearch.queryKeywords.isEmpty ? '' : state.query,
          ),
        );
        if (voiceSearch.queryKeywords.isNotEmpty) {
          await _search(
            emit,
            query: '',
            sortOrder: state.sortOrder,
            queryKeywords: voiceSearch.queryKeywords,
          );
        }
      },
    );
  }

  Future<void> _onDeleteVoiceSearch(
    _DeleteVoiceSearch event,
    Emitter<SearchState> emit,
  ) async {
    final voiceSearchId = state.voiceSearchId;
    if (voiceSearchId == null) return;

    emit(state.copyWith(voiceStatus: VoiceStatus.deleting, failure: null));

    final result = await _searchRepository.deleteVoiceSearch(
      voiceSearchId: voiceSearchId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(voiceStatus: VoiceStatus.error, failure: failure),
      ),
      (_) => emit(
        state.copyWith(
          voiceStatus: VoiceStatus.none,
          voiceSearchId: null,
          voiceAudioUrl: null,
          failure: null,
          status: SearchStatus.initial,
        ),
      ),
    );
  }

  Future<void> _onRetryVoiceSearch(
    _RetryVoiceSearch event,
    Emitter<SearchState> emit,
  ) async {
    final voiceSearchId = state.voiceSearchId;
    if (voiceSearchId == null) return;

    emit(
      state.copyWith(
        voiceStatus: VoiceStatus.polling,
        failure: null,
      ),
    );

    final result = await _searchRepository.retryVoiceSearch(
      voiceSearchId: voiceSearchId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          voiceStatus: VoiceStatus.error,
          failure: failure,
        ),
      ),
      (_) => add(const SearchEvent.checkVoiceSearch()),
    );
  }

  Future<void> _search(
    Emitter<SearchState> emit, {
    required String query,
    required SearchSortOrder sortOrder,
    List<String>? queryKeywords,
  }) async {
    final effectiveKeywords =
        queryKeywords ?? (query.isEmpty ? state.queryKeywords : <String>[]);
    emit(
      state.copyWith(
        query: query,
        sortOrder: sortOrder,
        cards: [],
        queryKeywords: effectiveKeywords,
        hasMore: true,
        status: SearchStatus.loading,
        failure: null,
      ),
    );

    final keywords =
        effectiveKeywords.isEmpty ? [query.trim()] : effectiveKeywords;

    final result = await _searchRepository.searchCards(
      query: keywords,
      sortOrder: sortOrder,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: SearchStatus.error, failure: failure),
      ),
      (cards) {
        _firstLoadCount = cards.length;
        emit(
          state.copyWith(
            status: SearchStatus.loaded,
            cards: cards,
            hasMore: cards.length >= (_firstLoadCount ?? 1) && cards.length > 8,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _userStateSub?.cancel();
    await _voiceSearchTriggerSub?.cancel();
    return super.close();
  }
}
