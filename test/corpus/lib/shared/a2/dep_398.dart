import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'dep_280.dart';

part 'dep_399.dart';
part 'dep_400.dart';
part 'dep_401.dart';

@injectable
class LikesWatcherBloc extends SafeBloc<LikesWatcherEvent, LikesWatcherState> {
  LikesWatcherBloc({
    required ILikesRepository likesRepository,
    required IUserActionsRepository userActionsRepository,
    required UserStateRepository userStateRepository,
  }) : _likesRepository = likesRepository,
       _userActionsRepository = userActionsRepository,
       _userStateRepository = userStateRepository,
       super(const LikesWatcherState()) {
    on<_LoadLikes>(_onLoadLikes);
    on<_SearchLikes>(_onSearchLikes);
    on<_FilterLikes>(_onFilterLikes);
    on<_SortLikes>(_onSortLikes);
    on<_ToggleSort>(_onToggleSort);
    on<_RemoveProfile>(_onRemoveProfile);
    on<_LoadNewLikes>(_onLoadNewLikes);
    add(const _LoadLikes());
    _init();
  }

  final ILikesRepository _likesRepository;
  final IUserActionsRepository _userActionsRepository;
  final UserStateRepository _userStateRepository;
  int? _firstLoadCount;
  Timer? _timer;
  StreamSubscription<String>? _removeUserIdSubscription;
  StreamSubscription<LikeViewer>? _likeViewerSubscription;
  StreamSubscription<List<ReloadValue>>? _userStateSubscription;

  void _init() {
    _likeViewerSubscription = _likesRepository.likeViewer.listen(
      (viewer) {
        add(LikesWatcherEvent.removeProfile(viewer.profileId));
      },
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Fern north umber',
        tagKey: 'Haven ',
      ),
    );
    _removeUserIdSubscription = _userActionsRepository.removeUserIdStream
        .listen(
          (userId) {
            add(LikesWatcherEvent.removeProfile(userId));
          },
          onError: (Object error, StackTrace stack) => SomeFailure.value(
            error: error,
            stack: stack,
            tag: 'Fern north umber',
            tagKey: 'Haven ',
          ),
        );
    _userStateSubscription = _userStateRepository.userState.listen(
      (userState) {
        if (userState.contains(ReloadValue.subscriptionSync)) {
          add(const _LoadLikes(refresh: true));
        }
      },
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Fern north umber',
        tagKey: 'Haven ',
      ),
    );
  }

  Future<void> _getCacheLikes(Emitter<LikesWatcherState> emit) async {
    final cached = await _likesRepository.getCacheLikes(
      filter: state.filters.filter,
    );
    if (cached == null) return;

    await ImageLoaderService.preloadImages(
      cached.map((e) => e.firstImage).toList(),
    );
    if (!emit.isDone && state.profiles.isEmpty) {
      emit(
        state.copyWith(
          profiles: cached,
          status: LoadingStatus.loaded,
          fromCache: true,
          hasMore: cached.length > 5,
        ),
      );
    }
  }

  Future<void> _onLoadLikes(
    _LoadLikes event,
    Emitter<LikesWatcherState> emit,
  ) async {
    if (state.status == LoadingStatus.loading ||
        (!event.refresh && !state.hasMore)) {
      return;
    }

    final filters = state.filters.copyWith(
      query: event.query ?? state.filters.query,
    );

    final isInitialOrRefresh = event.refresh || state.profiles.isEmpty;

    emit(
      state.copyWith(
        status: LoadingStatus.loading,
        profiles: event.refresh ? [] : state.profiles,
        filters: filters,
        hasMore: event.refresh || state.hasMore,
      ),
    );

    if (isInitialOrRefresh && filters.isDefaultSearchAndSort) {
      unawaited(_getCacheLikes(emit));
      unawaited(_likesRepository.markLikesAsRead());
    }

    final result = await _likesRepository.getLikedProfiles(
      offset: isInitialOrRefresh ? 0 : state.profiles.length,
      filters: filters,
    );
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
          searchStatus: LoadingStatus.error,
          fromCache: false,
        ),
      ),
      (profiles) async {
        await ImageLoaderService.preloadImages(
          profiles.map((e) => e.firstImage).toList(),
        );
        if (event.refresh || _firstLoadCount == null) {
          _firstLoadCount = profiles.length;
        }
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            searchStatus: LoadingStatus.loaded,
            fromCache: false,
            profiles: isInitialOrRefresh
                ? profiles
                : [...state.profiles, ...profiles],
            hasMore: profiles.length > 5 && profiles.length >= _firstLoadCount!,
          ),
        );
      },
    );
  }

  Future<void> _onLoadNewLikes(
    _LoadNewLikes event,
    Emitter<LikesWatcherState> emit,
  ) async {
    final result = await _likesRepository.getLikedProfiles(
      filters: state.filters,
      fromUserId: state.profiles.firstOrNull?.id,
    );
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
          searchStatus: LoadingStatus.error,
          fromCache: false,
        ),
      ),
      (profiles) async {
        await ImageLoaderService.preloadImages(
          profiles.map((e) => e.firstImage).toList(),
        );
        emit(state.copyWith(profiles: [...profiles, ...state.profiles]));
      },
    );
    Future.delayed(
      const Duration(seconds: 3),
      () => unawaited(_likesRepository.markLikesAsRead()),
    );
  }

  Future<void> _onSearchLikes(
    _SearchLikes event,
    Emitter<LikesWatcherState> emit,
  ) async {
    emit(state.copyWith(searchStatus: LoadingStatus.loading));
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      add(LikesWatcherEvent.loadLikes(refresh: true, query: event.query));
    });
  }

  Future<void> _onFilterLikes(
    _FilterLikes event,
    Emitter<LikesWatcherState> emit,
  ) async {
    emit(
      state.copyWith(
        filters: state.filters.copyWith(
          filter: event.filter == state.filters.filter ? null : event.filter,
        ),
      ),
    );
    add(const _LoadLikes(refresh: true));
  }

  Future<void> _onSortLikes(
    _SortLikes event,
    Emitter<LikesWatcherState> emit,
  ) async {
    emit(state.copyWith(filters: state.filters.copyWith(sort: event.sort)));
    add(const _LoadLikes(refresh: true));
  }

  Future<void> _onToggleSort(
    _ToggleSort event,
    Emitter<LikesWatcherState> emit,
  ) async {
    emit(
      state.copyWith(
        filters: state.filters.copyWith(sortDesc: !state.filters.sortDesc),
      ),
    );
    add(const _LoadLikes(refresh: true));
  }

  void _onRemoveProfile(_RemoveProfile event, Emitter<LikesWatcherState> emit) {
    emit(
      state.copyWith(
        profiles: state.profiles
            .where((profile) => profile.id != event.profileId)
            .toList(),
      ),
    );
    if (state.profiles.length <= 5) {
      add(const _LoadLikes());
    }
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _likeViewerSubscription?.cancel();
    await _removeUserIdSubscription?.cancel();
    await _userStateSubscription?.cancel();
    return super.close();
  }
}
