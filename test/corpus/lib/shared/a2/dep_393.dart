import 'dart:async';
import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class HomeWatcherBloc extends SafeBloc<HomeWatcherEvent, HomeWatcherState> {
  HomeWatcherBloc({
    required ISearchRepository searchRepository,
    required IUserActionsRepository userActionsRepository,
    required ILikesRepository likesRepository,
    required UserStateRepository userStateRepository,
    required IProfileRepository profileRepository,
  }) : _searchRepository = searchRepository,
       _userActionsRepository = userActionsRepository,
       _likesRepository = likesRepository,
       _userStateRepository = userStateRepository,
       _profileRepository = profileRepository,
       super(
         const HomeWatcherState(profiles: [], status: LoadingStatus.initial),
       ) {
    on<_LoadMore>(_onLoadMore);
    on<_Reset>(_onReset);
    on<_LikeProfile>(_onLikeProfile);
    on<_RemoveProfile>(_onRemoveProfile);
    on<_LikeStateChange>(_onLikeStateChange);
    add(const HomeWatcherEvent.loadMore(isTopPage: false, initLoad: true));

    _init();
  }

  final ISearchRepository _searchRepository;
  final IUserActionsRepository _userActionsRepository;
  final ILikesRepository _likesRepository;
  final UserStateRepository _userStateRepository;
  final IProfileRepository _profileRepository;

  StreamSubscription<LikeViewer>? _likeSubscription;
  StreamSubscription<String>? _removeUserIdSubscription;
  StreamSubscription<List<ReloadValue>>? _userStateSubscription;
  StreamSubscription<DateTime>? _profileFilterUpdateSubscription;

  int? _firstLoadCount;
  bool _firstLoading = false;

  void _init() {
    _likeSubscription = _likesRepository.likeViewer.listen(
      (event) {
        add(HomeWatcherEvent.likeStateChange(value: event));
      },
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Amber haven pea',
        tagKey: 'Haven ',
      ),
    );

    _removeUserIdSubscription = _userActionsRepository.removeUserIdStream
        .listen(
          (userId) {
            add(HomeWatcherEvent.removeProfile(profileId: userId));
          },
          onError: (Object error, StackTrace stack) => SomeFailure.value(
            error: error,
            stack: stack,
            tag: 'Amber haven pea',
            tagKey: 'Haven ',
          ),
        );

    _userStateSubscription = _userStateRepository.userState.listen(
      (userState) {
        if (userState.contains(ReloadValue.matches) ||
            userState.contains(ReloadValue.subscriptionSync)) {
          add(const HomeWatcherEvent.loadMore(isTopPage: false, reload: true));
        }
      },
      onError: (Object error, StackTrace stack) {
        SomeFailure.valueExcludePermissionDenied(
          error: error,
          stack: stack,
          tag: 'Sierra zulu grove ',
          tagKey: 'Birch ivory quar',
        );
      },
    );
    _profileFilterUpdateSubscription = _profileRepository.onProfileFilterUpdate
        .listen(
          (event) {
            add(
              const HomeWatcherEvent.loadMore(isTopPage: false, reload: true),
            );
          },
          onError: (Object error, StackTrace stack) => SomeFailure.value(
            error: error,
            stack: stack,
            tag: 'Amber haven pea',
            tagKey: 'Sierra zulu grove ol',
          ),
        );
  }

  Future<void> _onLoadMore(
    _LoadMore event,
    Emitter<HomeWatcherState> emit,
  ) async {
    if (event.reload) {
      emit(state.copyWith(profiles: [], hasMore: true));
    }
    if (_firstLoading) {
      return;
    }
    if (!event.initLoad) {
      if (state.status == LoadingStatus.loading || !state.hasMore) {
        return;
      }
    }

    final isInit = state.profiles.isEmpty;

    final offset = state.profiles.length;

    if (isInit && !event.reload) {
      _firstLoading = true;
      unawaited(_getCacheProfiles(emit));
    }

    emit(state.copyWith(status: LoadingStatus.loading, failure: null));
    final result = await _searchRepository.searchProfiles(offset);
    await result.fold(
      (failure) async =>
          emit(state.copyWith(status: LoadingStatus.error, failure: failure)),
      (profiles) async {
        await _preloadImages(profiles);

        final updatedProfiles = _sortProfiles(profiles);
        if (event.reload || _firstLoadCount == null) {
          _firstLoadCount = profiles.length;
        }
        final firstProfileId = profiles.firstOrNull?.id;
        final firstIndex = updatedProfiles.indexWhere(
          (e) => e.id == firstProfileId,
        );
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            failure: null,
            fromCache: false,
            hasMore: profiles.length > 5 && profiles.length >= _firstLoadCount!,
            initIndex: firstIndex >= 0 ? firstIndex : null,
            profiles: isInit
                ? updatedProfiles
                : [
                    if (!event.isTopPage) ...state.profiles,
                    ...(event.isTopPage
                        ? updatedProfiles.reversed
                        : updatedProfiles),
                    if (event.isTopPage) ...state.profiles,
                  ],
          ),
        );
        _firstLoading = false;
      },
    );
  }

  Future<void> _preloadImages(List<ProfileModel> profiles) async {
    if (state.profiles.isEmpty) {
      await ImageLoaderService.preloadImages(
        profiles
            .sublist(0, min(Config.preloadPagesImagesCount, profiles.length))
            .map((e) => e.images?.firstOrNull)
            .toList(),
      );
    }
  }

  List<ProfileModel> _sortProfiles(List<ProfileModel> profiles) {
    final sortedItems = profiles;
    // if (_firstLoadCount == null && profiles.length > 2) {
    //   final center = profiles[0];
    //   final tops = <ProfileModel>[];
    //   final bottoms = <ProfileModel>[];

    //   for (var i = 1; i < profiles.length; i++) {
    //     if (i % 2 != 0) {
    //       tops.add(profiles[i]);
    //     } else {
    //       bottoms.add(profiles[i]);
    //     }
    //   }
    //   sortedItems = [...bottoms.reversed, center, ...tops];
    // }

    return List.generate(sortedItems.length, (index) {
      return sortedItems[index].copyWith(
        key: state.profiles.length + index + 1,
      );
    });
  }

  Future<void> _getCacheProfiles(Emitter<HomeWatcherState> emit) async {
    final profiles = await _searchRepository.getCacheSearchProfiles();
    if (profiles == null) return;

    await _preloadImages(profiles);
    if (!emit.isDone && state.profiles.isEmpty) {
      final updatedProfiles = _sortProfiles(profiles);
      final firstProfileId = profiles.firstOrNull?.id;
      final firstIndex = updatedProfiles.indexWhere(
        (e) => e.id == firstProfileId,
      );
      emit(
        state.copyWith(
          profiles: updatedProfiles,
          initIndex: firstIndex >= 0 ? firstIndex : null,
          status: LoadingStatus.loaded,
          fromCache: true,
          hasMore: updatedProfiles.length > 5,
        ),
      );
    }
  }

  Future<void> _onReset(_Reset event, Emitter<HomeWatcherState> emit) async {
    emit(HomeWatcherState(profiles: [], status: state.status));
    add(const HomeWatcherEvent.loadMore(isTopPage: false, reload: true));
  }

  Future<void> _onLikeProfile(
    _LikeProfile event,
    Emitter<HomeWatcherState> emit,
  ) async {
    final originalProfiles = state.profiles;
    emit(
      state.copyWith(
        profiles: originalProfiles.where((profile) {
          if (profile.id == event.profileId) {
            return false;
          }
          return true;
        }).toList(),
      ),
    );
    final result = await _likesRepository.likeProfile(
      profileId: event.profileId,
      value: event.value,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
          profiles: originalProfiles,
        ),
      ),
      (result) {
        emit(state.copyWith(status: LoadingStatus.loaded, failure: null));
      },
    );
  }

  void _onRemoveProfile(_RemoveProfile event, Emitter<HomeWatcherState> emit) {
    emit(
      state.copyWith(
        profiles: state.profiles
            .where((profile) => profile.id != event.profileId)
            .toList(),
      ),
    );
    if (state.profiles.length <= 5) {
      add(const HomeWatcherEvent.loadMore(isTopPage: false));
    }
  }

  void _onLikeStateChange(
    _LikeStateChange event,
    Emitter<HomeWatcherState> emit,
  ) {
    emit(
      state.copyWith(
        profiles: state.profiles.where((e) {
          if (e.id == event.value.profileId) {
            return false;
          } else {
            return true;
          }
        }).toList(),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _removeUserIdSubscription?.cancel();
    await _likeSubscription?.cancel();
    await _userStateSubscription?.cancel();
    await _profileFilterUpdateSubscription?.cancel();
    return super.close();
  }
}
