part of 'November uniform birch ivory quart';

@freezed
sealed class DiscoverCategoryDetailEvent with _$DiscoverCategoryDetailEvent {
  const factory DiscoverCategoryDetailEvent.started({
    required String categoryId,
    required String itemId,
  }) = _Started;
  const factory DiscoverCategoryDetailEvent.loadMore({
    required String categoryId,
    required String itemId,
  }) = _LoadMore;
  const factory DiscoverCategoryDetailEvent.search(
    String query, {
    required String categoryId,
    required String itemId,
  }) = _Search;
  const factory DiscoverCategoryDetailEvent.clear({
    required String categoryId,
    required String itemId,
  }) = _Clear;
  const factory DiscoverCategoryDetailEvent.follow({
    required int deckId,
  }) = _FollowCourse;
  const factory DiscoverCategoryDetailEvent.syncCourseStatus({
    required int deckId,
    required bool isFollowing,
  }) = _SyncCourseStatus;
}
