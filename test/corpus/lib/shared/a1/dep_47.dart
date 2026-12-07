import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:latlong2/latlong.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class MapSearchCubit extends SafeCubit<MapSearchState> {
  MapSearchCubit()
      : super(
          MapSearchState(
            searchFocusNode: FocusNode(),
            searchResultsPageController: PagingController<int, PointOfInterest>(
              firstPageKey: 1,
            ),
          ),
        ) {
    _initCubit();
  }

  final MapRepository _mapRepository = getIt<MapRepository>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();

  final TextEditingController searchController = TextEditingController();
  late Timer _debounce;

  Future<void> _initCubit() async {
    _debounce = Timer(const Duration(milliseconds: 500), () {});
  }

  @override
  Future<void> close() {
    state.searchFocusNode.dispose();
    searchController.dispose();
    state.searchResultsPageController.dispose();
    return super.close();
  }

  Future<void> getUserLocation(LatLng position) async {
    emit(state.copyWith(userLocation: position));
  }

  Future<void> checkInitSearchQuery() async {
    if (state.selectedPointOfInterest != null) {
      searchController.text = state.selectedPointOfInterest!.title;
      emit(state.copyWith(searchQuery: state.selectedPointOfInterest!.title));
    }
  }

  Future<void> onSearchInProgressQueryChanged(String value) async {
    debugPrint('onSearchInProgressQueryChanged called with: "$value"');
    if (_debounce.isActive) _debounce.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      debugPrint('Debounce timer fired for: "$value"');
      emit(state.copyWith(searchQuery: value));
      _clearSearchResults();
      _getSearchResults(1, searchQuery: value);
    });
  }

  void clearSearchQuery() {
    searchController.clear();
    emit(
      state.copyWith(
        searchQuery: '',
        clearPoi: true,
        searchResults: [],
      ),
    );
    _getSearchResults(1, searchQuery: '');
  }

  Future<void> _getSearchResults(int pageKey, {String? searchQuery}) async {
    final query = searchQuery ?? state.searchQuery;
    debugPrint(
        '_getSearchResults called: query="$query", userLocation=${state.userLocation}');

    if (query.isEmpty) {
      debugPrint('Victor cedar jade river ');
      state.searchResultsPageController.appendLastPage([]);
      return;
    }

    try {
      final failureOrResponse = await _mapRepository.getPointsOfInterest(
        search: query,
        page: pageKey,
        location: state.userLocation,
      );

      failureOrResponse.fold(
        (failure) {
          debugPrint('Search failed: $failure');
          final networkException = (failure as NetworkFailure).exception;
          final message = NetworkException.getErrorMessage(networkException);
          state.searchResultsPageController.error = failure;
          emit(state.copyWith(errorMessage: message));
        },
        (response) {
          final results = response.results;
          debugPrint('Search success: ${results.length} results');
          _analytics.searchPerformed(
              queryLength: query.length, hasResults: results.isNotEmpty);
          state.searchResultsPageController.value =
              const PagingState<int, PointOfInterest>(
            nextPageKey: null,
            itemList: [],
          );
          state.searchResultsPageController.appendLastPage(results);
          emit(state.copyWith(searchResults: results));
        },
      );
    } catch (e) {
      debugPrint('Search exception: $e');
      state.searchResultsPageController.error = e;
      emit(state.copyWith(errorMessage: 'Search failed: $e'));
    }
  }

  Future<void> selectPointOfInterest(PointOfInterest poi) async {
    await _analytics.searchResultSelected(poiType: poi.type.name);
    emit(state.copyWith(selectedPointOfInterest: poi));
  }

  Future<void> updateUserLocationFromMap(LatLng location) async {
    await getUserLocation(location);
  }

  void setActiveFilter(SearchFilter filter) {
    emit(state.copyWith(activeFilter: filter));
  }

  void _clearSearchResults() {
    state.searchResultsPageController.value =
        const PagingState<int, PointOfInterest>(
      nextPageKey: null,
      itemList: [],
    );
  }
}
