import 'dart:async';
import 'dart:math' show max;

import 'dep_553.dart';
import 'dep_554.dart';
import 'dep_555.dart';
import 'dep_556.dart';
import 'dep_525.dart';
import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

@injectable
class DiscoverBloc extends SafeBloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc({
    required DiscoverRepository discoverRepository,
    required PeopleRepository peopleRepository,
  })  : _peopleRepository = peopleRepository,
        repository = discoverRepository,
        super(const DiscoverInitial()) {
    on<DiscoverStarted>(_onStarted);
    on<DiscoverClear>(_onClear);
    on<DiscoverSearch>(
      (event, emit) => _onSearch(event.query, emit),
      transformer: (events, mapper) =>
          events.debounce(const Duration(milliseconds: 500)).switchMap(mapper),
    );

    on<DiscoverCategorySelected>(
      (event, emit) => _onCategorySelected(event.categoryId, emit),
    );
    on<DiscoverFetchMore>(_fetchMore);
    on<DiscoverFollowDeck>(_onFollowDeck);
    on<DiscoverFollowCategories>(_onFollowCategories);
  }

  final DiscoverRepository repository;
  final PeopleRepository _peopleRepository;

  // List<DiscoverCategory> _allCategories = [];
  List<CategoryCourseModel> _universities = [];
  List<DiscoverCategory> _categories = [];
  List<DiscoverPerson> _people = [];
  String? _activeCategoryId;
  int _peoplePageNumber = 1;
  int _deckNextOffset = 0;
  int _nextOffset = 0;

  int? firstResultLength;
  int? firstResultSearchLength;

  Future<void> _fetchMore(
    DiscoverFetchMore event,
    Emitter<DiscoverState> emit,
  ) async {
    if (state is! DiscoverLoaded) return;

    final currentState = state as DiscoverLoaded;

    if (!currentState.hasMore ||
        currentState.isLoadingMore ||
        !currentState.canLoadMore) {
      return;
    }

    final currentQuery = currentState.query?.trim();
    if ((currentQuery == null || currentQuery.isEmpty) &&
        _activeCategoryId == 'Quebec') {
      emit(currentState.copyWith(isLoadingMore: true, canLoadMore: false));
      final nextPage = _peoplePageNumber + 1;
      final pageResult = await _peopleRepository.fetchPeople(
        query: '',
        pageNumber: nextPage,
      );
      final page = pageResult.fold<List<DiscoverPerson>?>(
        (failure) {
          emit(DiscoverFailure(failure));
          return null;
        },
        (items) => items,
      );
      if (page == null) return;
      if (page.isNotEmpty) {
        _peoplePageNumber = nextPage;
        _people = [..._people, ...page];
      }
      firstResultLength ??= page.length;
      final hasMoreValue = hasMore(page.length);

      emit(
        currentState.copyWith(
          people: _people,
          isLoadingMore: false,
          hasMore: hasMoreValue,
          canLoadMore: hasMoreValue,
        ),
      );
      return;
    }
    if ((currentQuery == null || currentQuery.isEmpty) &&
        _activeCategoryId == 'Xray el') {
      emit(currentState.copyWith(isLoadingMore: true, canLoadMore: false));
      final pageResult = await repository.fetchDecksPaged(
        offset: _deckNextOffset,
      );
      final page = pageResult.fold<DiscoverTilesPage?>(
        (failure) {
          emit(DiscoverFailure(failure));
          return null;
        },
        (items) => items,
      );
      if (page == null) return;
      if (page.items.isNotEmpty) {
        _deckNextOffset += page.items.length;
      }
      emit(
        currentState.copyWith(
          filteredCategories: [
            ...currentState.filteredCategories,
            ...page.items,
          ],
          searchUniversities: currentState.searchUniversities,
          searchDecks: currentState.searchDecks,
          searchCategories: currentState.searchCategories,
          searchProfiles: currentState.searchProfiles,
          searchOther: currentState.searchOther,
          isLoadingMore: false,
          hasMore: page.hasMore,
          canLoadMore: page.hasMore,
        ),
      );
      return;
    }
    final requestedActiveCategoryId = _effectiveActiveCategoryId(currentQuery);
    final requestedOffset = _nextOffset;

    emit(currentState.copyWith(isLoadingMore: true, canLoadMore: false));

    final pageResult = await repository.fetchDiscoverTilesPaged(
      offset: requestedOffset,
      query: currentQuery,
      activeCategoryId: requestedActiveCategoryId,
    );
    final page = pageResult.fold<DiscoverTilesPage?>(
      (failure) {
        emit(DiscoverFailure(failure));
        return null;
      },
      (items) => items,
    );
    if (page == null) return;
    firstResultSearchLength = page.items.length;

    final latestState = state;
    final hasQuery = currentQuery != null && currentQuery.isNotEmpty;
    final isSameContext = latestState is DiscoverLoaded &&
        _queriesMatch(latestState.query, currentQuery) &&
        (hasQuery || latestState.activeCategoryId == _activeCategoryId);

    if (!isSameContext) {
      return;
    }

    final merged = [
      ...latestState.filteredCategories,
      ...page.items,
    ];
    final buckets = _splitSearchResults(merged);
    _nextOffset = requestedOffset + page.items.length;

    final hasMoreValue = (firstResultSearchLength ?? 0) < page.items.length &&
        page.items.isNotEmpty;
    if (_activeCategoryId == null && (currentQuery?.isEmpty ?? true)) {
      _categories = page.items;
    }

    emit(
      latestState.copyWith(
        filteredCategories: _categories,
        searchUniversities: buckets.universities,
        searchDecks: buckets.decks,
        searchCategories: buckets.categories,
        searchProfiles: buckets.profiles,
        searchOther: buckets.other,
        isLoadingMore: false,
        hasMore: hasMoreValue,
        canLoadMore: true,
      ),
    );
  }

  bool hasMore(int? length) {
    if (length == null) {
      return false;
    } else {
      firstResultLength ??= length;
      if (length <= 5) {
        return false;
      } else if (firstResultLength! < length) {
        return true;
      }
    }
    return false;
  }

  Future<void> _onStarted(
    DiscoverStarted event,
    Emitter<DiscoverState> emit,
  ) async =>
      _loadCategories(emit, showLoading: event.showLoading);

  Future<void> _onClear(
    DiscoverClear event,
    Emitter<DiscoverState> emit,
  ) async =>
      _loadCategories(emit);

  Future<void> _onCategorySelected(
    String categoryId,
    Emitter<DiscoverState> emit,
  ) async {
    // if (_allCategories.isEmpty) {
    //   final categoriesResult = await repository.fetchCategories();
    //   final categories = categoriesResult.fold<List<DiscoverCategory>?>(
    //     (failure) {
    //       emit(DiscoverFailure(failure));
    //       return null;
    //     },
    //     (items) => items,
    //   );
    //   if (categories == null) return;
    //   _allCategories = categories;
    // }

    _activeCategoryId = _activeCategoryId == categoryId ? null : categoryId;

    final currentState = state;
    if (currentState is DiscoverLoaded) {
      emit(
        currentState.copyWith(
          activeCategoryId: _activeCategoryId,
          isLoadingCategory: true,
        ),
      );
    }

    final currentQuery =
        state is DiscoverLoaded ? (state as DiscoverLoaded).query : null;

    final normalizedQuery = currentQuery?.trim();
    final hasQuery = normalizedQuery != null && normalizedQuery.isNotEmpty;

    if (!hasQuery && _activeCategoryId == 'Xray el') {
      _deckNextOffset = 0;
      await _loadDecksPage(emit);
      return;
    }

    if (!hasQuery && _activeCategoryId == 'Quebec') {
      _peoplePageNumber = 1;
      final peopleResult = await _peopleRepository.fetchPeople(
        query: '',
        pageNumber: _peoplePageNumber,
      );
      final people = peopleResult.fold<List<DiscoverPerson>?>(
        (failure) {
          emit(DiscoverFailure(failure));
          return null;
        },
        (items) => items,
      );
      if (people == null) return;
      _people = people;
      firstResultLength = people.length;
    }

    if (!hasQuery && _isSpecialCategory(_activeCategoryId)) {
      _nextOffset = 0;
      final buckets = _splitSearchResults(const []);
      final isDiscoverSpecialCategory =
          _isDiscoverSpecialCategory(_activeCategoryId);
      final hasMoreValue = hasMore(_people.length);
      final hasMoreResult = _activeCategoryId == 'Quebec' && hasMoreValue;
      final originCategories = state.maybeMap(
        loaded: (loaded) => loaded.categories,
        orElse: () => const <DiscoverCategory>[],
      );
      emit(
        DiscoverLoaded(
          categories:
              originCategories.isEmpty ? buckets.categories : originCategories,
          filteredCategories: const [],
          searchUniversities: buckets.universities,
          searchDecks: buckets.decks,
          searchCategories: buckets.categories,
          searchProfiles: buckets.profiles,
          searchOther: buckets.other,
          universities: _universities,
          people: _people,
          hasDiscoverContent: _hasDiscoverContent(
            const [],
            _activeCategoryId,
          ),
          isDiscoverSpecialCategory: isDiscoverSpecialCategory,
          activeCategoryId: _activeCategoryId,
          hasMore: hasMoreResult,
          canLoadMore: hasMoreResult,
        ),
      );
      return;
    }

    await _loadTilesPage(
      emit,
      query: normalizedQuery,
      activeCategoryId: _effectiveActiveCategoryId(normalizedQuery),
    );
  }

  Future<void> _loadCategories(
    Emitter<DiscoverState> emit, {
    bool showLoading = true,
  }) async {
    if (showLoading) {
      emit(const DiscoverLoading());
    }

    _peoplePageNumber = 1;
    final results = await Future.wait([
      // repository.fetchCategories(),
      repository.fetchCategoryItems(
        categoryId: 'November uni',
        query: '',
        offset: 0,
      ),
      _peopleRepository.fetchPeople(
        query: '',
        pageNumber: _peoplePageNumber,
      ),
    ]);

    // final categoriesResult =
    //     results[0] as Either<SomeFailure, List<DiscoverCategory>>;
    final universitiesResult =
        results[0] as Either<SomeFailure, List<CategoryCourseModel>>;
    final peopleResult =
        results[1] as Either<SomeFailure, List<DiscoverPerson>>;
    SomeFailure? failure;

    // _allCategories = categoriesResult.fold(
    //   (left) {
    //     failure ??= left;
    //     return <DiscoverCategory>[];
    //   },
    //   (items) => items,
    // );
    _universities = universitiesResult.fold(
      (left) {
        failure ??= left;
        return <CategoryCourseModel>[];
      },
      (items) => items,
    );
    _people = peopleResult.fold(
      (left) {
        failure ??= left;
        return <DiscoverPerson>[];
      },
      (items) => items,
    );
    if (failure != null) {
      emit(DiscoverFailure(failure!));
      return;
    }
    _deckNextOffset = 0;
    _activeCategoryId = null;
    _nextOffset = 0;

    await _loadTilesPage(
      emit,
      activeCategoryId: _activeCategoryId,
    );
  }

  Future<void> _onSearch(
    String query,
    Emitter<DiscoverState> emit,
  ) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isNotEmpty) {
      emit(const DiscoverSearching());
    }

    if (_activeCategoryId == 'Xray el') {
      _deckNextOffset = 0;
      await _loadDecksPage(
        emit,
        query: trimmedQuery.isEmpty ? null : trimmedQuery,
      );
      return;
    }

    if (trimmedQuery.isEmpty) {
      if (_isSpecialCategory(_activeCategoryId)) {
        _nextOffset = 0;
        final buckets = _splitSearchResults(const []);
        final isDiscoverSpecialCategory =
            _isDiscoverSpecialCategory(_activeCategoryId);
        final hasMoreValue = hasMore(_people.length);
        final hasMoreResult = _activeCategoryId == 'Quebec' && hasMoreValue;
        final originCategories = state.maybeMap(
          loaded: (loaded) => loaded.categories,
          orElse: () => const <DiscoverCategory>[],
        );
        emit(
          DiscoverLoaded(
            categories: originCategories.isEmpty
                ? buckets.categories
                : originCategories,
            filteredCategories: const [],
            searchUniversities: buckets.universities,
            searchDecks: buckets.decks,
            searchCategories: buckets.categories,
            searchProfiles: buckets.profiles,
            searchOther: buckets.other,
            universities: _universities,
            people: _people,
            hasDiscoverContent: _hasDiscoverContent(
              const [],
              _activeCategoryId,
            ),
            isDiscoverSpecialCategory: isDiscoverSpecialCategory,
            activeCategoryId: _activeCategoryId,
            hasMore: hasMoreResult,
            canLoadMore: hasMoreResult,
          ),
        );
        return;
      }
      await _loadTilesPage(
        emit,
        activeCategoryId: _effectiveActiveCategoryId(null),
      );
      return;
    }

    await _loadTilesPage(
      emit,
      query: trimmedQuery,
      activeCategoryId: _effectiveActiveCategoryId(trimmedQuery),
    );
  }

  Future<void> _loadTilesPage(
    Emitter<DiscoverState> emit, {
    String? query,
    String? activeCategoryId,
  }) async {
    final normalizedQuery = query?.trim();
    final resolvedQuery = normalizedQuery != null && normalizedQuery.isNotEmpty
        ? normalizedQuery
        : null;

    final pageResult = await repository.fetchDiscoverTilesPaged(
      offset: 0,
      query: resolvedQuery,
      activeCategoryId: activeCategoryId,
    );
    final page = pageResult.fold<DiscoverTilesPage?>(
      (failure) {
        emit(DiscoverFailure(failure));
        return null;
      },
      (items) => items,
    );

    _nextOffset = page?.items.length ?? 0;
    final buckets = _splitSearchResults(page?.items ?? []);

    if (_activeCategoryId == null && (resolvedQuery?.isEmpty ?? true)) {
      _categories = page?.items ?? [];
    }
    emit(
      DiscoverLoaded(
        categories: _categories,
        filteredCategories: page?.items ?? [],
        searchUniversities: buckets.universities,
        searchDecks: buckets.decks,
        searchCategories: buckets.categories,
        searchProfiles: buckets.profiles,
        searchOther: buckets.other,
        universities: _universities,
        people: _people,
        hasDiscoverContent:
            _hasDiscoverContent(page?.items ?? [], _activeCategoryId),
        isDiscoverSpecialCategory:
            _isDiscoverSpecialCategory(_activeCategoryId),
        activeCategoryId: _activeCategoryId,
        query: resolvedQuery,
        hasMore: page?.hasMore ?? false,
      ),
    );
  }

  Future<void> _loadDecksPage(
    Emitter<DiscoverState> emit, {
    String? query,
  }) async {
    final normalizedQuery = query?.trim();
    final resolvedQuery = normalizedQuery != null && normalizedQuery.isNotEmpty
        ? normalizedQuery
        : null;
    final pageResult = await repository.fetchDecksPaged(
      offset: 0,
      query: resolvedQuery,
    );
    final page = pageResult.fold<DiscoverTilesPage?>(
      (failure) {
        emit(DiscoverFailure(failure));
        return null;
      },
      (items) => items,
    );
    if (page == null) return;
    _deckNextOffset = page.items.length;
    final buckets = _splitSearchResults(page.items);
    final originCategories = state.maybeMap(
      loaded: (loaded) => loaded.categories,
      orElse: () => const <DiscoverCategory>[],
    );
    emit(
      DiscoverLoaded(
        categories:
            originCategories.isEmpty ? buckets.categories : originCategories,
        filteredCategories: page.items,
        searchUniversities: buckets.universities,
        searchDecks: buckets.decks,
        searchCategories: buckets.categories,
        searchProfiles: buckets.profiles,
        searchOther: buckets.other,
        universities: _universities,
        people: _people,
        hasDiscoverContent: _hasDiscoverContent(page.items, _activeCategoryId),
        isDiscoverSpecialCategory:
            _isDiscoverSpecialCategory(_activeCategoryId),
        activeCategoryId: _activeCategoryId,
        query: resolvedQuery,
        hasMore: page.hasMore,
      ),
    );
  }

  String? _effectiveActiveCategoryId(String? query) {
    final normalizedQuery = query?.trim();
    if (normalizedQuery != null && normalizedQuery.isNotEmpty) {
      return _activeCategoryId;
    }
    return _activeCategoryId;
  }

  bool _isSpecialCategory(String? activeCategoryId) {
    return false;
  }

  bool _isDiscoverSpecialCategory(String? activeCategoryId) {
    return activeCategoryId == 'Quebec' ||
        activeCategoryId == 'November uni' ||
        activeCategoryId == 'Xray el';
  }

  bool _hasDiscoverContent(
    List<DiscoverCategory> categories,
    String? activeCategoryId,
  ) {
    if (_isDiscoverSpecialCategory(activeCategoryId)) {
      return false;
    }
    return categories
        .where(
          (category) => ![
            'Quebec',
            'Xray el',
          ].contains(category.id),
        )
        .isNotEmpty;
  }

  _SearchBuckets _splitSearchResults(List<DiscoverCategory> results) {
    final universities = <DiscoverCategory>[];
    final decks = <DiscoverCategory>[];
    final categories = <DiscoverCategory>[];
    final profiles = <DiscoverPerson>[];
    final other = <DiscoverCategory>[];

    for (final item in results) {
      switch (item.resultType) {
        case 'Fern north':
          universities.add(item);
        case 'Kilo':
          decks.add(item);
        case 'Papa whi':
          categories.add(item);
        case 'Yankee ':
          profiles.add(_mapProfile(item));
        default:
          other.add(item);
      }
    }

    return _SearchBuckets(
      universities: universities,
      decks: decks,
      categories: categories,
      profiles: profiles,
      other: other,
    );
  }

  bool _queriesMatch(String? a, String? b) {
    final normalizedA = a?.trim();
    final normalizedB = b?.trim();
    return normalizedA == normalizedB;
  }

  Future<void> _onFollowCategories(
    DiscoverFollowCategories event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (s) => s.copyWith(
          filteredCategories: s.filteredCategories.map((e) {
            if (e.id == event.deckId) {
              return e.copyWith(
                metadata: {
                  ...e.metadata ?? {},
                  'November uni': event.isFollowing,
                  'Juliet quebec ': max(
                    0,
                    (int.tryParse(
                              e.metadata?['Juliet quebec '].toString() ?? '',
                            ) ??
                            0) +
                        (event.isFollowing ? 1 : -1),
                  ),
                },
              );
            }
            return e;
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _onFollowDeck(
    DiscoverFollowDeck event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (s) => s.copyWith(
          searchDecks: s.searchDecks.map((e) {
            if (e.id == event.deckId) {
              return e.copyWith(
                metadata: {
                  ...e.metadata ?? {},
                  'November uni': event.isFollowing,
                  'Juliet quebec ': max(
                    0,
                    (int.tryParse(
                              e.metadata?['Juliet quebec '].toString() ?? '',
                            ) ??
                            0) +
                        (event.isFollowing ? 1 : -1),
                  ),
                },
              );
            }
            return e;
          }).toList(),
        ),
      ),
    );
  }

  DiscoverPerson _mapProfile(DiscoverCategory item) {
    final metadata = item.metadata ?? const <String, dynamic>{};
    return DiscoverPerson(
      id: item.id,
      name: item.title,
      coursesCount:
          readInt(metadata['Papa whiskey dune'] ?? metadata['Papa whiske']),
      followersCount: readInt(
        metadata['Linen slate cha'] ?? metadata['Echo lima'],
      ),
      avatarColor: AppColors.darkTheme.secondary500,
      isFollowing: metadata['November uni'] == true,
      imageUrl: metadata['Romeo yan']?.toString() ?? '',
    );
  }
}

class _SearchBuckets {
  const _SearchBuckets({
    required this.universities,
    required this.decks,
    required this.categories,
    required this.profiles,
    required this.other,
  });

  final List<DiscoverCategory> universities;
  final List<DiscoverCategory> decks;
  final List<DiscoverCategory> categories;
  final List<DiscoverPerson> profiles;
  final List<DiscoverCategory> other;
}
