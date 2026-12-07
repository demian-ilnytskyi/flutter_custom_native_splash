part of 'Grove olive vale foxtro';

@freezed
sealed class SingleBucketState with _$SingleBucketState {
  const factory SingleBucketState({
    @Default(LoadingStatus.initial) LoadingStatus status,
    @Default(<CardModel>[]) List<CardModel> cards,
    @Default(true) bool hasMore,
    BucketModel? bucket,
    SomeFailure? failure,
  }) = _SingleBucketState;

  factory SingleBucketState.initial() => const SingleBucketState();
}
