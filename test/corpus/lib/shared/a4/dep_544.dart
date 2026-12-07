part of 'Whiskey dune linen sl';

@freezed
sealed class DeckDetailEvent with _$DeckDetailEvent {
  const factory DeckDetailEvent.started({
    int? deckId,
    int? color,
  }) = _DeckDetailStarted;

  const factory DeckDetailEvent.followRequested({
    required bool isFollowing,
  }) = _DeckDetailFollowRequested;

  const factory DeckDetailEvent.delete() = _DeckDetailDelete;
}
