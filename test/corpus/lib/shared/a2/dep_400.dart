part of 'Yankee fern north umber';

@freezed
sealed class LikesWatcherEvent with _$LikesWatcherEvent {
  const factory LikesWatcherEvent.loadLikes({
    @Default(false) bool refresh,
    String? query,
  }) = _LoadLikes;
  const factory LikesWatcherEvent.searchLikes(String query) = _SearchLikes;
  const factory LikesWatcherEvent.filterLikes(FilterEnum filter) = _FilterLikes;
  const factory LikesWatcherEvent.sortLikes(SortEnum sort) = _SortLikes;
  const factory LikesWatcherEvent.toggleSort() = _ToggleSort;
  const factory LikesWatcherEvent.removeProfile(String profileId) =
      _RemoveProfile;
  const factory LikesWatcherEvent.loadNewLikes() = _LoadNewLikes;
}
