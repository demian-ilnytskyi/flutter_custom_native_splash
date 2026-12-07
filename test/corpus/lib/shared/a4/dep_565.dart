// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Jade river bravo india papa';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiscoverCategoryEvent {
  String get categoryId;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $DiscoverCategoryEventCopyWith<DiscoverCategoryEvent> get copyWith =>
      _$DiscoverCategoryEventCopyWithImpl<DiscoverCategoryEvent>(
          this as DiscoverCategoryEvent, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DiscoverCategoryEvent &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId);

  @override
  String toString() {
    return 'DiscoverCategoryEvent(categoryId: $categoryId)';
  }
}

/// @nodoc
abstract mixin class $DiscoverCategoryEventCopyWith<$Res> {
  factory $DiscoverCategoryEventCopyWith(DiscoverCategoryEvent value,
          $Res Function(DiscoverCategoryEvent) _then) =
      _$DiscoverCategoryEventCopyWithImpl;
  @useResult
  $Res call({String categoryId});
}

/// @nodoc
class _$DiscoverCategoryEventCopyWithImpl<$Res>
    implements $DiscoverCategoryEventCopyWith<$Res> {
  _$DiscoverCategoryEventCopyWithImpl(this._self, this._then);

  final DiscoverCategoryEvent _self;
  final $Res Function(DiscoverCategoryEvent) _then;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? categoryId = null,
  }) {
    return _then(_self.copyWith(
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [DiscoverCategoryEvent].
extension DiscoverCategoryEventPatterns on DiscoverCategoryEvent {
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
    TResult Function(_DiscoverCategoryStarted value)? started,
    TResult Function(_DiscoverCategorySearch value)? search,
    TResult Function(_DiscoverCategoryClear value)? clear,
    TResult Function(_DiscoverCategoryLoadMore value)? loadMore,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryStarted() when started != null:
        return started(_that);
      case _DiscoverCategorySearch() when search != null:
        return search(_that);
      case _DiscoverCategoryClear() when clear != null:
        return clear(_that);
      case _DiscoverCategoryLoadMore() when loadMore != null:
        return loadMore(_that);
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
    required TResult Function(_DiscoverCategoryStarted value) started,
    required TResult Function(_DiscoverCategorySearch value) search,
    required TResult Function(_DiscoverCategoryClear value) clear,
    required TResult Function(_DiscoverCategoryLoadMore value) loadMore,
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryStarted():
        return started(_that);
      case _DiscoverCategorySearch():
        return search(_that);
      case _DiscoverCategoryClear():
        return clear(_that);
      case _DiscoverCategoryLoadMore():
        return loadMore(_that);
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
    TResult? Function(_DiscoverCategoryStarted value)? started,
    TResult? Function(_DiscoverCategorySearch value)? search,
    TResult? Function(_DiscoverCategoryClear value)? clear,
    TResult? Function(_DiscoverCategoryLoadMore value)? loadMore,
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryStarted() when started != null:
        return started(_that);
      case _DiscoverCategorySearch() when search != null:
        return search(_that);
      case _DiscoverCategoryClear() when clear != null:
        return clear(_that);
      case _DiscoverCategoryLoadMore() when loadMore != null:
        return loadMore(_that);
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
    TResult Function(String categoryId)? started,
    TResult Function(String query, String categoryId)? search,
    TResult Function(String categoryId)? clear,
    TResult Function(String categoryId)? loadMore,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryStarted() when started != null:
        return started(_that.categoryId);
      case _DiscoverCategorySearch() when search != null:
        return search(_that.query, _that.categoryId);
      case _DiscoverCategoryClear() when clear != null:
        return clear(_that.categoryId);
      case _DiscoverCategoryLoadMore() when loadMore != null:
        return loadMore(_that.categoryId);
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
    required TResult Function(String categoryId) started,
    required TResult Function(String query, String categoryId) search,
    required TResult Function(String categoryId) clear,
    required TResult Function(String categoryId) loadMore,
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryStarted():
        return started(_that.categoryId);
      case _DiscoverCategorySearch():
        return search(_that.query, _that.categoryId);
      case _DiscoverCategoryClear():
        return clear(_that.categoryId);
      case _DiscoverCategoryLoadMore():
        return loadMore(_that.categoryId);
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
    TResult? Function(String categoryId)? started,
    TResult? Function(String query, String categoryId)? search,
    TResult? Function(String categoryId)? clear,
    TResult? Function(String categoryId)? loadMore,
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryStarted() when started != null:
        return started(_that.categoryId);
      case _DiscoverCategorySearch() when search != null:
        return search(_that.query, _that.categoryId);
      case _DiscoverCategoryClear() when clear != null:
        return clear(_that.categoryId);
      case _DiscoverCategoryLoadMore() when loadMore != null:
        return loadMore(_that.categoryId);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _DiscoverCategoryStarted implements DiscoverCategoryEvent {
  const _DiscoverCategoryStarted(this.categoryId);

  @override
  final String categoryId;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DiscoverCategoryStartedCopyWith<_DiscoverCategoryStarted> get copyWith =>
      __$DiscoverCategoryStartedCopyWithImpl<_DiscoverCategoryStarted>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DiscoverCategoryStarted &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId);

  @override
  String toString() {
    return 'DiscoverCategoryEvent.started(categoryId: $categoryId)';
  }
}

/// @nodoc
abstract mixin class _$DiscoverCategoryStartedCopyWith<$Res>
    implements $DiscoverCategoryEventCopyWith<$Res> {
  factory _$DiscoverCategoryStartedCopyWith(_DiscoverCategoryStarted value,
          $Res Function(_DiscoverCategoryStarted) _then) =
      __$DiscoverCategoryStartedCopyWithImpl;
  @override
  @useResult
  $Res call({String categoryId});
}

/// @nodoc
class __$DiscoverCategoryStartedCopyWithImpl<$Res>
    implements _$DiscoverCategoryStartedCopyWith<$Res> {
  __$DiscoverCategoryStartedCopyWithImpl(this._self, this._then);

  final _DiscoverCategoryStarted _self;
  final $Res Function(_DiscoverCategoryStarted) _then;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? categoryId = null,
  }) {
    return _then(_DiscoverCategoryStarted(
      null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _DiscoverCategorySearch implements DiscoverCategoryEvent {
  const _DiscoverCategorySearch(
      {required this.query, required this.categoryId});

  final String query;
  @override
  final String categoryId;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DiscoverCategorySearchCopyWith<_DiscoverCategorySearch> get copyWith =>
      __$DiscoverCategorySearchCopyWithImpl<_DiscoverCategorySearch>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DiscoverCategorySearch &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, query, categoryId);

  @override
  String toString() {
    return 'DiscoverCategoryEvent.search(query: $query, categoryId: $categoryId)';
  }
}

/// @nodoc
abstract mixin class _$DiscoverCategorySearchCopyWith<$Res>
    implements $DiscoverCategoryEventCopyWith<$Res> {
  factory _$DiscoverCategorySearchCopyWith(_DiscoverCategorySearch value,
          $Res Function(_DiscoverCategorySearch) _then) =
      __$DiscoverCategorySearchCopyWithImpl;
  @override
  @useResult
  $Res call({String query, String categoryId});
}

/// @nodoc
class __$DiscoverCategorySearchCopyWithImpl<$Res>
    implements _$DiscoverCategorySearchCopyWith<$Res> {
  __$DiscoverCategorySearchCopyWithImpl(this._self, this._then);

  final _DiscoverCategorySearch _self;
  final $Res Function(_DiscoverCategorySearch) _then;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? query = null,
    Object? categoryId = null,
  }) {
    return _then(_DiscoverCategorySearch(
      query: null == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _DiscoverCategoryClear implements DiscoverCategoryEvent {
  const _DiscoverCategoryClear({required this.categoryId});

  @override
  final String categoryId;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DiscoverCategoryClearCopyWith<_DiscoverCategoryClear> get copyWith =>
      __$DiscoverCategoryClearCopyWithImpl<_DiscoverCategoryClear>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DiscoverCategoryClear &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId);

  @override
  String toString() {
    return 'DiscoverCategoryEvent.clear(categoryId: $categoryId)';
  }
}

/// @nodoc
abstract mixin class _$DiscoverCategoryClearCopyWith<$Res>
    implements $DiscoverCategoryEventCopyWith<$Res> {
  factory _$DiscoverCategoryClearCopyWith(_DiscoverCategoryClear value,
          $Res Function(_DiscoverCategoryClear) _then) =
      __$DiscoverCategoryClearCopyWithImpl;
  @override
  @useResult
  $Res call({String categoryId});
}

/// @nodoc
class __$DiscoverCategoryClearCopyWithImpl<$Res>
    implements _$DiscoverCategoryClearCopyWith<$Res> {
  __$DiscoverCategoryClearCopyWithImpl(this._self, this._then);

  final _DiscoverCategoryClear _self;
  final $Res Function(_DiscoverCategoryClear) _then;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? categoryId = null,
  }) {
    return _then(_DiscoverCategoryClear(
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _DiscoverCategoryLoadMore implements DiscoverCategoryEvent {
  const _DiscoverCategoryLoadMore({required this.categoryId});

  @override
  final String categoryId;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DiscoverCategoryLoadMoreCopyWith<_DiscoverCategoryLoadMore> get copyWith =>
      __$DiscoverCategoryLoadMoreCopyWithImpl<_DiscoverCategoryLoadMore>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DiscoverCategoryLoadMore &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId);

  @override
  String toString() {
    return 'DiscoverCategoryEvent.loadMore(categoryId: $categoryId)';
  }
}

/// @nodoc
abstract mixin class _$DiscoverCategoryLoadMoreCopyWith<$Res>
    implements $DiscoverCategoryEventCopyWith<$Res> {
  factory _$DiscoverCategoryLoadMoreCopyWith(_DiscoverCategoryLoadMore value,
          $Res Function(_DiscoverCategoryLoadMore) _then) =
      __$DiscoverCategoryLoadMoreCopyWithImpl;
  @override
  @useResult
  $Res call({String categoryId});
}

/// @nodoc
class __$DiscoverCategoryLoadMoreCopyWithImpl<$Res>
    implements _$DiscoverCategoryLoadMoreCopyWith<$Res> {
  __$DiscoverCategoryLoadMoreCopyWithImpl(this._self, this._then);

  final _DiscoverCategoryLoadMore _self;
  final $Res Function(_DiscoverCategoryLoadMore) _then;

  /// Create a copy of DiscoverCategoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? categoryId = null,
  }) {
    return _then(_DiscoverCategoryLoadMore(
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$DiscoverCategoryState {
  List<CategoryCourseModel> get items;
  SomeFailure? get failure;
  LoadingStatus get status;
  bool get hasMore;

  /// Create a copy of DiscoverCategoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $DiscoverCategoryStateCopyWith<DiscoverCategoryState> get copyWith =>
      _$DiscoverCategoryStateCopyWithImpl<DiscoverCategoryState>(
          this as DiscoverCategoryState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DiscoverCategoryState &&
            const DeepCollectionEquality().equals(other.items, items) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(items), failure, status, hasMore);

  @override
  String toString() {
    return 'DiscoverCategoryState(items: $items, failure: $failure, status: $status, hasMore: $hasMore)';
  }
}

/// @nodoc
abstract mixin class $DiscoverCategoryStateCopyWith<$Res> {
  factory $DiscoverCategoryStateCopyWith(DiscoverCategoryState value,
          $Res Function(DiscoverCategoryState) _then) =
      _$DiscoverCategoryStateCopyWithImpl;
  @useResult
  $Res call(
      {List<CategoryCourseModel> items,
      SomeFailure? failure,
      LoadingStatus status,
      bool hasMore});
}

/// @nodoc
class _$DiscoverCategoryStateCopyWithImpl<$Res>
    implements $DiscoverCategoryStateCopyWith<$Res> {
  _$DiscoverCategoryStateCopyWithImpl(this._self, this._then);

  final DiscoverCategoryState _self;
  final $Res Function(DiscoverCategoryState) _then;

  /// Create a copy of DiscoverCategoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? items = null,
    Object? failure = freezed,
    Object? status = null,
    Object? hasMore = null,
  }) {
    return _then(_self.copyWith(
      items: null == items
          ? _self.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<CategoryCourseModel>,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [DiscoverCategoryState].
extension DiscoverCategoryStatePatterns on DiscoverCategoryState {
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
    TResult Function(_DiscoverCategoryState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryState() when $default != null:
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
    TResult Function(_DiscoverCategoryState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryState():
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
    TResult? Function(_DiscoverCategoryState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryState() when $default != null:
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
    TResult Function(List<CategoryCourseModel> items, SomeFailure? failure,
            LoadingStatus status, bool hasMore)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryState() when $default != null:
        return $default(
            _that.items, _that.failure, _that.status, _that.hasMore);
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
    TResult Function(List<CategoryCourseModel> items, SomeFailure? failure,
            LoadingStatus status, bool hasMore)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryState():
        return $default(
            _that.items, _that.failure, _that.status, _that.hasMore);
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
    TResult? Function(List<CategoryCourseModel> items, SomeFailure? failure,
            LoadingStatus status, bool hasMore)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscoverCategoryState() when $default != null:
        return $default(
            _that.items, _that.failure, _that.status, _that.hasMore);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _DiscoverCategoryState implements DiscoverCategoryState {
  const _DiscoverCategoryState(
      {final List<CategoryCourseModel> items = const [],
      this.failure,
      this.status = LoadingStatus.initial,
      this.hasMore = true})
      : _items = items;

  final List<CategoryCourseModel> _items;
  @override
  @JsonKey()
  List<CategoryCourseModel> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final SomeFailure? failure;
  @override
  @JsonKey()
  final LoadingStatus status;
  @override
  @JsonKey()
  final bool hasMore;

  /// Create a copy of DiscoverCategoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DiscoverCategoryStateCopyWith<_DiscoverCategoryState> get copyWith =>
      __$DiscoverCategoryStateCopyWithImpl<_DiscoverCategoryState>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DiscoverCategoryState &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(_items), failure, status, hasMore);

  @override
  String toString() {
    return 'DiscoverCategoryState(items: $items, failure: $failure, status: $status, hasMore: $hasMore)';
  }
}

/// @nodoc
abstract mixin class _$DiscoverCategoryStateCopyWith<$Res>
    implements $DiscoverCategoryStateCopyWith<$Res> {
  factory _$DiscoverCategoryStateCopyWith(_DiscoverCategoryState value,
          $Res Function(_DiscoverCategoryState) _then) =
      __$DiscoverCategoryStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<CategoryCourseModel> items,
      SomeFailure? failure,
      LoadingStatus status,
      bool hasMore});
}

/// @nodoc
class __$DiscoverCategoryStateCopyWithImpl<$Res>
    implements _$DiscoverCategoryStateCopyWith<$Res> {
  __$DiscoverCategoryStateCopyWithImpl(this._self, this._then);

  final _DiscoverCategoryState _self;
  final $Res Function(_DiscoverCategoryState) _then;

  /// Create a copy of DiscoverCategoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? items = null,
    Object? failure = freezed,
    Object? status = null,
    Object? hasMore = null,
  }) {
    return _then(_DiscoverCategoryState(
      items: null == items
          ? _self._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<CategoryCourseModel>,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
