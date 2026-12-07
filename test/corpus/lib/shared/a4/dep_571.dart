// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'November uniform birch ivory quart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiscoverCategoryDetailState {
  List<CategoryDetailModel> get items;
  String get query;
  bool get hasMore;
  LoadingStatus get loadingStatus;
  SomeFailure? get failure;

  /// Create a copy of DiscoverCategoryDetailState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $DiscoverCategoryDetailStateCopyWith<DiscoverCategoryDetailState>
      get copyWith => _$DiscoverCategoryDetailStateCopyWithImpl<
              DiscoverCategoryDetailState>(
          this as DiscoverCategoryDetailState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DiscoverCategoryDetailState &&
            const DeepCollectionEquality().equals(other.items, items) &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.loadingStatus, loadingStatus) ||
                other.loadingStatus == loadingStatus) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(items),
      query,
      hasMore,
      loadingStatus,
      failure);

  @override
  String toString() {
    return 'DiscoverCategoryDetailState(items: $items, query: $query, hasMore: $hasMore, loadingStatus: $loadingStatus, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class $DiscoverCategoryDetailStateCopyWith<$Res> {
  factory $DiscoverCategoryDetailStateCopyWith(
          DiscoverCategoryDetailState value,
          $Res Function(DiscoverCategoryDetailState) _then) =
      _$DiscoverCategoryDetailStateCopyWithImpl;
  @useResult
  $Res call(
      {List<CategoryDetailModel> items,
      String query,
      bool hasMore,
      LoadingStatus loadingStatus,
      SomeFailure? failure});
}

/// @nodoc
class _$DiscoverCategoryDetailStateCopyWithImpl<$Res>
    implements $DiscoverCategoryDetailStateCopyWith<$Res> {
  _$DiscoverCategoryDetailStateCopyWithImpl(this._self, this._then);

  final DiscoverCategoryDetailState _self;
  final $Res Function(DiscoverCategoryDetailState) _then;

  /// Create a copy of DiscoverCategoryDetailState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? items = null,
    Object? query = null,
    Object? hasMore = null,
    Object? loadingStatus = null,
    Object? failure = freezed,
  }) {
    return _then(_self.copyWith(
      items: null == items
          ? _self.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<CategoryDetailModel>,
      query: null == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
      loadingStatus: null == loadingStatus
          ? _self.loadingStatus
          : loadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }
}

/// Adds pattern-matching-related methods to [DiscoverCategoryDetailState].
extension DiscoverCategoryDetailStatePatterns on DiscoverCategoryDetailState {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_DiscoverCategoryDetailState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryDetailState() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_DiscoverCategoryDetailState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryDetailState():
        return $default(_that);
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_DiscoverCategoryDetailState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryDetailState() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(List<CategoryDetailModel> items, String query,
            bool hasMore, LoadingStatus loadingStatus, SomeFailure? failure)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryDetailState() when $default != null:
        return $default(_that.items, _that.query, _that.hasMore,
            _that.loadingStatus, _that.failure);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(List<CategoryDetailModel> items, String query,
            bool hasMore, LoadingStatus loadingStatus, SomeFailure? failure)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryDetailState():
        return $default(_that.items, _that.query, _that.hasMore,
            _that.loadingStatus, _that.failure);
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(List<CategoryDetailModel> items, String query,
            bool hasMore, LoadingStatus loadingStatus, SomeFailure? failure)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryDetailState() when $default != null:
        return $default(_that.items, _that.query, _that.hasMore,
            _that.loadingStatus, _that.failure);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _DiscoverCategoryDetailState implements DiscoverCategoryDetailState {
  const _DiscoverCategoryDetailState(
      {required final List<CategoryDetailModel> items,
      required this.query,
      required this.hasMore,
      this.loadingStatus = LoadingStatus.initial,
      this.failure})
      : _items = items;

  final List<CategoryDetailModel> _items;
  @override
  List<CategoryDetailModel> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String query;
  @override
  final bool hasMore;
  @override
  @JsonKey()
  final LoadingStatus loadingStatus;
  @override
  final SomeFailure? failure;

  /// Create a copy of DiscoverCategoryDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DiscoverCategoryDetailStateCopyWith<_DiscoverCategoryDetailState>
      get copyWith => __$DiscoverCategoryDetailStateCopyWithImpl<
          _DiscoverCategoryDetailState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DiscoverCategoryDetailState &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.loadingStatus, loadingStatus) ||
                other.loadingStatus == loadingStatus) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_items),
      query,
      hasMore,
      loadingStatus,
      failure);

  @override
  String toString() {
    return 'DiscoverCategoryDetailState(items: $items, query: $query, hasMore: $hasMore, loadingStatus: $loadingStatus, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class _$DiscoverCategoryDetailStateCopyWith<$Res>
    implements $DiscoverCategoryDetailStateCopyWith<$Res> {
  factory _$DiscoverCategoryDetailStateCopyWith(
          _DiscoverCategoryDetailState value,
          $Res Function(_DiscoverCategoryDetailState) _then) =
      __$DiscoverCategoryDetailStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<CategoryDetailModel> items,
      String query,
      bool hasMore,
      LoadingStatus loadingStatus,
      SomeFailure? failure});
}

/// @nodoc
class __$DiscoverCategoryDetailStateCopyWithImpl<$Res>
    implements _$DiscoverCategoryDetailStateCopyWith<$Res> {
  __$DiscoverCategoryDetailStateCopyWithImpl(this._self, this._then);

  final _DiscoverCategoryDetailState _self;
  final $Res Function(_DiscoverCategoryDetailState) _then;

  /// Create a copy of DiscoverCategoryDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? items = null,
    Object? query = null,
    Object? hasMore = null,
    Object? loadingStatus = null,
    Object? failure = freezed,
  }) {
    return _then(_DiscoverCategoryDetailState(
      items: null == items
          ? _self._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<CategoryDetailModel>,
      query: null == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
      loadingStatus: null == loadingStatus
          ? _self.loadingStatus
          : loadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }
}

/// @nodoc
mixin _$DiscoverCategoryDetailEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DiscoverCategoryDetailEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Ivory quartz alpha hotel osca';
  }
}

/// @nodoc
class $DiscoverCategoryDetailEventCopyWith<$Res> {
  $DiscoverCategoryDetailEventCopyWith(DiscoverCategoryDetailEvent _,
      $Res Function(DiscoverCategoryDetailEvent) __);
}

/// Adds pattern-matching-related methods to [DiscoverCategoryDetailEvent].
extension DiscoverCategoryDetailEventPatterns on DiscoverCategoryDetailEvent {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Started value)? started,
    TResult Function(_LoadMore value)? loadMore,
    TResult Function(_Search value)? search,
    TResult Function(_Clear value)? clear,
    TResult Function(_FollowCourse value)? follow,
    TResult Function(_SyncCourseStatus value)? syncCourseStatus,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _LoadMore() when loadMore != null:
        return loadMore(_that);
      case _Search() when search != null:
        return search(_that);
      case _Clear() when clear != null:
        return clear(_that);
      case _FollowCourse() when follow != null:
        return follow(_that);
      case _SyncCourseStatus() when syncCourseStatus != null:
        return syncCourseStatus(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Started value) started,
    required TResult Function(_LoadMore value) loadMore,
    required TResult Function(_Search value) search,
    required TResult Function(_Clear value) clear,
    required TResult Function(_FollowCourse value) follow,
    required TResult Function(_SyncCourseStatus value) syncCourseStatus,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that);
      case _LoadMore():
        return loadMore(_that);
      case _Search():
        return search(_that);
      case _Clear():
        return clear(_that);
      case _FollowCourse():
        return follow(_that);
      case _SyncCourseStatus():
        return syncCourseStatus(_that);
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Started value)? started,
    TResult? Function(_LoadMore value)? loadMore,
    TResult? Function(_Search value)? search,
    TResult? Function(_Clear value)? clear,
    TResult? Function(_FollowCourse value)? follow,
    TResult? Function(_SyncCourseStatus value)? syncCourseStatus,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _LoadMore() when loadMore != null:
        return loadMore(_that);
      case _Search() when search != null:
        return search(_that);
      case _Clear() when clear != null:
        return clear(_that);
      case _FollowCourse() when follow != null:
        return follow(_that);
      case _SyncCourseStatus() when syncCourseStatus != null:
        return syncCourseStatus(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String categoryId, String itemId)? started,
    TResult Function(String categoryId, String itemId)? loadMore,
    TResult Function(String query, String categoryId, String itemId)? search,
    TResult Function(String categoryId, String itemId)? clear,
    TResult Function(int deckId)? follow,
    TResult Function(int deckId, bool isFollowing)? syncCourseStatus,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that.categoryId, _that.itemId);
      case _LoadMore() when loadMore != null:
        return loadMore(_that.categoryId, _that.itemId);
      case _Search() when search != null:
        return search(_that.query, _that.categoryId, _that.itemId);
      case _Clear() when clear != null:
        return clear(_that.categoryId, _that.itemId);
      case _FollowCourse() when follow != null:
        return follow(_that.deckId);
      case _SyncCourseStatus() when syncCourseStatus != null:
        return syncCourseStatus(_that.deckId, _that.isFollowing);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String categoryId, String itemId) started,
    required TResult Function(String categoryId, String itemId) loadMore,
    required TResult Function(String query, String categoryId, String itemId)
        search,
    required TResult Function(String categoryId, String itemId) clear,
    required TResult Function(int deckId) follow,
    required TResult Function(int deckId, bool isFollowing) syncCourseStatus,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that.categoryId, _that.itemId);
      case _LoadMore():
        return loadMore(_that.categoryId, _that.itemId);
      case _Search():
        return search(_that.query, _that.categoryId, _that.itemId);
      case _Clear():
        return clear(_that.categoryId, _that.itemId);
      case _FollowCourse():
        return follow(_that.deckId);
      case _SyncCourseStatus():
        return syncCourseStatus(_that.deckId, _that.isFollowing);
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String categoryId, String itemId)? started,
    TResult? Function(String categoryId, String itemId)? loadMore,
    TResult? Function(String query, String categoryId, String itemId)? search,
    TResult? Function(String categoryId, String itemId)? clear,
    TResult? Function(int deckId)? follow,
    TResult? Function(int deckId, bool isFollowing)? syncCourseStatus,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that.categoryId, _that.itemId);
      case _LoadMore() when loadMore != null:
        return loadMore(_that.categoryId, _that.itemId);
      case _Search() when search != null:
        return search(_that.query, _that.categoryId, _that.itemId);
      case _Clear() when clear != null:
        return clear(_that.categoryId, _that.itemId);
      case _FollowCourse() when follow != null:
        return follow(_that.deckId);
      case _SyncCourseStatus() when syncCourseStatus != null:
        return syncCourseStatus(_that.deckId, _that.isFollowing);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Started implements DiscoverCategoryDetailEvent {
  const _Started({required this.categoryId, required this.itemId});

  final String categoryId;
  final String itemId;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$StartedCopyWith<_Started> get copyWith =>
      __$StartedCopyWithImpl<_Started>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Started &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.itemId, itemId) || other.itemId == itemId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId, itemId);

  @override
  String toString() {
    return 'DiscoverCategoryDetailEvent.started(categoryId: $categoryId, itemId: $itemId)';
  }
}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res>
    implements $DiscoverCategoryDetailEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) =
      __$StartedCopyWithImpl;
  @useResult
  $Res call({String categoryId, String itemId});
}

/// @nodoc
class __$StartedCopyWithImpl<$Res> implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? categoryId = null,
    Object? itemId = null,
  }) {
    return _then(_Started(
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _LoadMore implements DiscoverCategoryDetailEvent {
  const _LoadMore({required this.categoryId, required this.itemId});

  final String categoryId;
  final String itemId;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$LoadMoreCopyWith<_LoadMore> get copyWith =>
      __$LoadMoreCopyWithImpl<_LoadMore>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoadMore &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.itemId, itemId) || other.itemId == itemId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId, itemId);

  @override
  String toString() {
    return 'DiscoverCategoryDetailEvent.loadMore(categoryId: $categoryId, itemId: $itemId)';
  }
}

/// @nodoc
abstract mixin class _$LoadMoreCopyWith<$Res>
    implements $DiscoverCategoryDetailEventCopyWith<$Res> {
  factory _$LoadMoreCopyWith(_LoadMore value, $Res Function(_LoadMore) _then) =
      __$LoadMoreCopyWithImpl;
  @useResult
  $Res call({String categoryId, String itemId});
}

/// @nodoc
class __$LoadMoreCopyWithImpl<$Res> implements _$LoadMoreCopyWith<$Res> {
  __$LoadMoreCopyWithImpl(this._self, this._then);

  final _LoadMore _self;
  final $Res Function(_LoadMore) _then;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? categoryId = null,
    Object? itemId = null,
  }) {
    return _then(_LoadMore(
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _Search implements DiscoverCategoryDetailEvent {
  const _Search(this.query, {required this.categoryId, required this.itemId});

  final String query;
  final String categoryId;
  final String itemId;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$SearchCopyWith<_Search> get copyWith =>
      __$SearchCopyWithImpl<_Search>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Search &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.itemId, itemId) || other.itemId == itemId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, query, categoryId, itemId);

  @override
  String toString() {
    return 'DiscoverCategoryDetailEvent.search(query: $query, categoryId: $categoryId, itemId: $itemId)';
  }
}

/// @nodoc
abstract mixin class _$SearchCopyWith<$Res>
    implements $DiscoverCategoryDetailEventCopyWith<$Res> {
  factory _$SearchCopyWith(_Search value, $Res Function(_Search) _then) =
      __$SearchCopyWithImpl;
  @useResult
  $Res call({String query, String categoryId, String itemId});
}

/// @nodoc
class __$SearchCopyWithImpl<$Res> implements _$SearchCopyWith<$Res> {
  __$SearchCopyWithImpl(this._self, this._then);

  final _Search _self;
  final $Res Function(_Search) _then;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? query = null,
    Object? categoryId = null,
    Object? itemId = null,
  }) {
    return _then(_Search(
      null == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _Clear implements DiscoverCategoryDetailEvent {
  const _Clear({required this.categoryId, required this.itemId});

  final String categoryId;
  final String itemId;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$ClearCopyWith<_Clear> get copyWith =>
      __$ClearCopyWithImpl<_Clear>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Clear &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.itemId, itemId) || other.itemId == itemId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId, itemId);

  @override
  String toString() {
    return 'DiscoverCategoryDetailEvent.clear(categoryId: $categoryId, itemId: $itemId)';
  }
}

/// @nodoc
abstract mixin class _$ClearCopyWith<$Res>
    implements $DiscoverCategoryDetailEventCopyWith<$Res> {
  factory _$ClearCopyWith(_Clear value, $Res Function(_Clear) _then) =
      __$ClearCopyWithImpl;
  @useResult
  $Res call({String categoryId, String itemId});
}

/// @nodoc
class __$ClearCopyWithImpl<$Res> implements _$ClearCopyWith<$Res> {
  __$ClearCopyWithImpl(this._self, this._then);

  final _Clear _self;
  final $Res Function(_Clear) _then;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? categoryId = null,
    Object? itemId = null,
  }) {
    return _then(_Clear(
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _FollowCourse implements DiscoverCategoryDetailEvent {
  const _FollowCourse({required this.deckId});

  final int deckId;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$FollowCourseCopyWith<_FollowCourse> get copyWith =>
      __$FollowCourseCopyWithImpl<_FollowCourse>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FollowCourse &&
            (identical(other.deckId, deckId) || other.deckId == deckId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, deckId);

  @override
  String toString() {
    return 'DiscoverCategoryDetailEvent.follow(deckId: $deckId)';
  }
}

/// @nodoc
abstract mixin class _$FollowCourseCopyWith<$Res>
    implements $DiscoverCategoryDetailEventCopyWith<$Res> {
  factory _$FollowCourseCopyWith(
          _FollowCourse value, $Res Function(_FollowCourse) _then) =
      __$FollowCourseCopyWithImpl;
  @useResult
  $Res call({int deckId});
}

/// @nodoc
class __$FollowCourseCopyWithImpl<$Res>
    implements _$FollowCourseCopyWith<$Res> {
  __$FollowCourseCopyWithImpl(this._self, this._then);

  final _FollowCourse _self;
  final $Res Function(_FollowCourse) _then;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? deckId = null,
  }) {
    return _then(_FollowCourse(
      deckId: null == deckId
          ? _self.deckId
          : deckId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _SyncCourseStatus implements DiscoverCategoryDetailEvent {
  const _SyncCourseStatus({required this.deckId, required this.isFollowing});

  final int deckId;
  final bool isFollowing;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$SyncCourseStatusCopyWith<_SyncCourseStatus> get copyWith =>
      __$SyncCourseStatusCopyWithImpl<_SyncCourseStatus>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SyncCourseStatus &&
            (identical(other.deckId, deckId) || other.deckId == deckId) &&
            (identical(other.isFollowing, isFollowing) ||
                other.isFollowing == isFollowing));
  }

  @override
  int get hashCode => Object.hash(runtimeType, deckId, isFollowing);

  @override
  String toString() {
    return 'DiscoverCategoryDetailEvent.syncCourseStatus(deckId: $deckId, isFollowing: $isFollowing)';
  }
}

/// @nodoc
abstract mixin class _$SyncCourseStatusCopyWith<$Res>
    implements $DiscoverCategoryDetailEventCopyWith<$Res> {
  factory _$SyncCourseStatusCopyWith(
          _SyncCourseStatus value, $Res Function(_SyncCourseStatus) _then) =
      __$SyncCourseStatusCopyWithImpl;
  @useResult
  $Res call({int deckId, bool isFollowing});
}

/// @nodoc
class __$SyncCourseStatusCopyWithImpl<$Res>
    implements _$SyncCourseStatusCopyWith<$Res> {
  __$SyncCourseStatusCopyWithImpl(this._self, this._then);

  final _SyncCourseStatus _self;
  final $Res Function(_SyncCourseStatus) _then;

  /// Create a copy of DiscoverCategoryDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? deckId = null,
    Object? isFollowing = null,
  }) {
    return _then(_SyncCourseStatus(
      deckId: null == deckId
          ? _self.deckId
          : deckId // ignore: cast_nullable_to_non_nullable
              as int,
      isFollowing: null == isFollowing
          ? _self.isFollowing
          : isFollowing // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
