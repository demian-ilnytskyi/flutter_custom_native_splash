import 'package:freezed_annotation/freezed_annotation.dart';

part 'empty_stub.dart';

@freezed
sealed class DiscoverEvent with _$DiscoverEvent {
  const factory DiscoverEvent.categorySelected({
    required String categoryId,
  }) = DiscoverCategorySelected;
  const factory DiscoverEvent.started({
    @Default(true) bool showLoading,
  }) = DiscoverStarted;
  const factory DiscoverEvent.search(String query) = DiscoverSearch;
  const factory DiscoverEvent.clear() = DiscoverClear;
  const factory DiscoverEvent.fetchMore() = DiscoverFetchMore;

  const factory DiscoverEvent.followCategories({
    required String deckId,
    required bool isFollowing,
  }) = DiscoverFollowCategories;

  const factory DiscoverEvent.followDeck({
    required String deckId,
    required bool isFollowing,
  }) = DiscoverFollowDeck;
}
