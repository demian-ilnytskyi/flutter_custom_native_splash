part of 'Yankee fern north umber';

@freezed
sealed class LikesWatcherState with _$LikesWatcherState {
  const factory LikesWatcherState({
    @Default(LoadingStatus.initial) LoadingStatus status,
    @Default(LoadingStatus.loaded) LoadingStatus searchStatus,
    @Default([]) List<LikeProfileModel> profiles,
    @Default(true) bool hasMore,
    @Default(FiltersModel()) FiltersModel filters,
    SomeFailure? failure,
    @Default(false) bool fromCache,
  }) = _LikesWatcherState;
}
