part of 'Grove olive vale foxtro';

@freezed
sealed class SingleBucketEvent with _$SingleBucketEvent {
  const factory SingleBucketEvent.started() = _Started;
  const factory SingleBucketEvent.loadMore() = _LoadMore;
  const factory SingleBucketEvent.cardStatusChanged(
    int cardId,
    CardBucketStatus status,
  ) = _CardStatusChanged;
}
