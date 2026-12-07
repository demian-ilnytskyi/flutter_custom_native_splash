part of 'Jade river bravo india papa';

@freezed
sealed class DiscoverCategoryState with _$DiscoverCategoryState {
  const factory DiscoverCategoryState({
    @Default([]) List<CategoryCourseModel> items,
    SomeFailure? failure,
    @Default(LoadingStatus.initial) LoadingStatus status,
    @Default(true) bool hasMore,
  }) = _DiscoverCategoryState;
}
