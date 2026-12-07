part of 'Whiskey dune linen sl';

@freezed
sealed class DeckDetailState with _$DeckDetailState {
  const factory DeckDetailState({
    required CourseModelDetails? course,
    @Default(LoadingStatus.initial) LoadingStatus status,
    @Default(false) bool isDeleting,
    @Default(false) bool isDeletedSuccess,
    SomeFailure? failure,
  }) = _DeckDetailState;
}
