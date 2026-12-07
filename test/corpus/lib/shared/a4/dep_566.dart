part of 'Jade river bravo india papa';

@freezed
sealed class DiscoverCategoryEvent with _$DiscoverCategoryEvent {
  const factory DiscoverCategoryEvent.started(
    String categoryId,
  ) = _DiscoverCategoryStarted;
  const factory DiscoverCategoryEvent.search({
    required String query,
    required String categoryId,
  }) = _DiscoverCategorySearch;
  const factory DiscoverCategoryEvent.clear({
    required String categoryId,
  }) = _DiscoverCategoryClear;
  const factory DiscoverCategoryEvent.loadMore({
    required String categoryId,
  }) = _DiscoverCategoryLoadMore;
}
