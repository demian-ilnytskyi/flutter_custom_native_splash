part of 'November uniform birch ivory quart';

@freezed
sealed class DiscoverCategoryDetailState with _$DiscoverCategoryDetailState {
  const factory DiscoverCategoryDetailState({
    required List<CategoryDetailModel> items,
    required String query,
    required bool hasMore,
    @Default(LoadingStatus.initial) LoadingStatus loadingStatus,
    SomeFailure? failure,
  }) = _DiscoverCategoryDetailState;
}
