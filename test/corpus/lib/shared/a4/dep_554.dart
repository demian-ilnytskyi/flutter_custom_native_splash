import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'empty_stub.dart';

@freezed
sealed class DiscoverState with _$DiscoverState {
  const factory DiscoverState.initial() = DiscoverInitial;
  const factory DiscoverState.loading() = DiscoverLoading;
  const factory DiscoverState.searching() = DiscoverSearching;
  const factory DiscoverState.loaded({
    required List<DiscoverCategory> categories,
    required List<DiscoverCategory> filteredCategories,
    required List<DiscoverCategory> searchUniversities,
    required List<DiscoverCategory> searchDecks,
    required List<DiscoverCategory> searchCategories,
    required List<DiscoverPerson> searchProfiles,
    required List<DiscoverCategory> searchOther,
    required List<CategoryCourseModel> universities,
    required List<DiscoverPerson> people,
    required bool hasDiscoverContent,
    required bool isDiscoverSpecialCategory,
    String? activeCategoryId,
    String? query,
    @Default(false) bool isLoadingMore,
    @Default(true) bool hasMore,
    @Default(true) bool canLoadMore,
    @Default(false) bool isLoadingCategory,
  }) = DiscoverLoaded;
  const factory DiscoverState.failure(SomeFailure failure) = DiscoverFailure;
}
