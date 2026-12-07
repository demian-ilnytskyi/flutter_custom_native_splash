// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Yankee fern north umber';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LikesWatcherEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is LikesWatcherEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Amber haven pearl w';
  }
}

/// @nodoc
class $LikesWatcherEventCopyWith<$Res> {
  $LikesWatcherEventCopyWith(
      LikesWatcherEvent _, $Res Function(LikesWatcherEvent) __);
}

/// Adds pattern-matching-related methods to [LikesWatcherEvent].
extension LikesWatcherEventPatterns on LikesWatcherEvent {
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
    TResult Function(_LoadLikes value)? loadLikes,
    TResult Function(_SearchLikes value)? searchLikes,
    TResult Function(_FilterLikes value)? filterLikes,
    TResult Function(_SortLikes value)? sortLikes,
    TResult Function(_ToggleSort value)? toggleSort,
    TResult Function(_RemoveProfile value)? removeProfile,
    TResult Function(_LoadNewLikes value)? loadNewLikes,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoadLikes() when loadLikes != null:
        return loadLikes(_that);
      case _SearchLikes() when searchLikes != null:
        return searchLikes(_that);
      case _FilterLikes() when filterLikes != null:
        return filterLikes(_that);
      case _SortLikes() when sortLikes != null:
        return sortLikes(_that);
      case _ToggleSort() when toggleSort != null:
        return toggleSort(_that);
      case _RemoveProfile() when removeProfile != null:
        return removeProfile(_that);
      case _LoadNewLikes() when loadNewLikes != null:
        return loadNewLikes(_that);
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
    required TResult Function(_LoadLikes value) loadLikes,
    required TResult Function(_SearchLikes value) searchLikes,
    required TResult Function(_FilterLikes value) filterLikes,
    required TResult Function(_SortLikes value) sortLikes,
    required TResult Function(_ToggleSort value) toggleSort,
    required TResult Function(_RemoveProfile value) removeProfile,
    required TResult Function(_LoadNewLikes value) loadNewLikes,
  }) {
    final _that = this;
    switch (_that) {
      case _LoadLikes():
        return loadLikes(_that);
      case _SearchLikes():
        return searchLikes(_that);
      case _FilterLikes():
        return filterLikes(_that);
      case _SortLikes():
        return sortLikes(_that);
      case _ToggleSort():
        return toggleSort(_that);
      case _RemoveProfile():
        return removeProfile(_that);
      case _LoadNewLikes():
        return loadNewLikes(_that);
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
    TResult? Function(_LoadLikes value)? loadLikes,
    TResult? Function(_SearchLikes value)? searchLikes,
    TResult? Function(_FilterLikes value)? filterLikes,
    TResult? Function(_SortLikes value)? sortLikes,
    TResult? Function(_ToggleSort value)? toggleSort,
    TResult? Function(_RemoveProfile value)? removeProfile,
    TResult? Function(_LoadNewLikes value)? loadNewLikes,
  }) {
    final _that = this;
    switch (_that) {
      case _LoadLikes() when loadLikes != null:
        return loadLikes(_that);
      case _SearchLikes() when searchLikes != null:
        return searchLikes(_that);
      case _FilterLikes() when filterLikes != null:
        return filterLikes(_that);
      case _SortLikes() when sortLikes != null:
        return sortLikes(_that);
      case _ToggleSort() when toggleSort != null:
        return toggleSort(_that);
      case _RemoveProfile() when removeProfile != null:
        return removeProfile(_that);
      case _LoadNewLikes() when loadNewLikes != null:
        return loadNewLikes(_that);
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
    TResult Function(bool refresh, String? query)? loadLikes,
    TResult Function(String query)? searchLikes,
    TResult Function(FilterEnum filter)? filterLikes,
    TResult Function(SortEnum sort)? sortLikes,
    TResult Function()? toggleSort,
    TResult Function(String profileId)? removeProfile,
    TResult Function()? loadNewLikes,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoadLikes() when loadLikes != null:
        return loadLikes(_that.refresh, _that.query);
      case _SearchLikes() when searchLikes != null:
        return searchLikes(_that.query);
      case _FilterLikes() when filterLikes != null:
        return filterLikes(_that.filter);
      case _SortLikes() when sortLikes != null:
        return sortLikes(_that.sort);
      case _ToggleSort() when toggleSort != null:
        return toggleSort();
      case _RemoveProfile() when removeProfile != null:
        return removeProfile(_that.profileId);
      case _LoadNewLikes() when loadNewLikes != null:
        return loadNewLikes();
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
    required TResult Function(bool refresh, String? query) loadLikes,
    required TResult Function(String query) searchLikes,
    required TResult Function(FilterEnum filter) filterLikes,
    required TResult Function(SortEnum sort) sortLikes,
    required TResult Function() toggleSort,
    required TResult Function(String profileId) removeProfile,
    required TResult Function() loadNewLikes,
  }) {
    final _that = this;
    switch (_that) {
      case _LoadLikes():
        return loadLikes(_that.refresh, _that.query);
      case _SearchLikes():
        return searchLikes(_that.query);
      case _FilterLikes():
        return filterLikes(_that.filter);
      case _SortLikes():
        return sortLikes(_that.sort);
      case _ToggleSort():
        return toggleSort();
      case _RemoveProfile():
        return removeProfile(_that.profileId);
      case _LoadNewLikes():
        return loadNewLikes();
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
    TResult? Function(bool refresh, String? query)? loadLikes,
    TResult? Function(String query)? searchLikes,
    TResult? Function(FilterEnum filter)? filterLikes,
    TResult? Function(SortEnum sort)? sortLikes,
    TResult? Function()? toggleSort,
    TResult? Function(String profileId)? removeProfile,
    TResult? Function()? loadNewLikes,
  }) {
    final _that = this;
    switch (_that) {
      case _LoadLikes() when loadLikes != null:
        return loadLikes(_that.refresh, _that.query);
      case _SearchLikes() when searchLikes != null:
        return searchLikes(_that.query);
      case _FilterLikes() when filterLikes != null:
        return filterLikes(_that.filter);
      case _SortLikes() when sortLikes != null:
        return sortLikes(_that.sort);
      case _ToggleSort() when toggleSort != null:
        return toggleSort();
      case _RemoveProfile() when removeProfile != null:
        return removeProfile(_that.profileId);
      case _LoadNewLikes() when loadNewLikes != null:
        return loadNewLikes();
      case _:
        return null;
    }
  }
}

/// @nodoc

class _LoadLikes implements LikesWatcherEvent {
  const _LoadLikes({this.refresh = false, this.query});

  @JsonKey()
  final bool refresh;
  final String? query;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$LoadLikesCopyWith<_LoadLikes> get copyWith =>
      __$LoadLikesCopyWithImpl<_LoadLikes>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoadLikes &&
            (identical(other.refresh, refresh) || other.refresh == refresh) &&
            (identical(other.query, query) || other.query == query));
  }

  @override
  int get hashCode => Object.hash(runtimeType, refresh, query);

  @override
  String toString() {
    return 'LikesWatcherEvent.loadLikes(refresh: $refresh, query: $query)';
  }
}

/// @nodoc
abstract mixin class _$LoadLikesCopyWith<$Res>
    implements $LikesWatcherEventCopyWith<$Res> {
  factory _$LoadLikesCopyWith(
          _LoadLikes value, $Res Function(_LoadLikes) _then) =
      __$LoadLikesCopyWithImpl;
  @useResult
  $Res call({bool refresh, String? query});
}

/// @nodoc
class __$LoadLikesCopyWithImpl<$Res> implements _$LoadLikesCopyWith<$Res> {
  __$LoadLikesCopyWithImpl(this._self, this._then);

  final _LoadLikes _self;
  final $Res Function(_LoadLikes) _then;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? refresh = null,
    Object? query = freezed,
  }) {
    return _then(_LoadLikes(
      refresh: null == refresh
          ? _self.refresh
          : refresh // ignore: cast_nullable_to_non_nullable
              as bool,
      query: freezed == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _SearchLikes implements LikesWatcherEvent {
  const _SearchLikes(this.query);

  final String query;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$SearchLikesCopyWith<_SearchLikes> get copyWith =>
      __$SearchLikesCopyWithImpl<_SearchLikes>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SearchLikes &&
            (identical(other.query, query) || other.query == query));
  }

  @override
  int get hashCode => Object.hash(runtimeType, query);

  @override
  String toString() {
    return 'LikesWatcherEvent.searchLikes(query: $query)';
  }
}

/// @nodoc
abstract mixin class _$SearchLikesCopyWith<$Res>
    implements $LikesWatcherEventCopyWith<$Res> {
  factory _$SearchLikesCopyWith(
          _SearchLikes value, $Res Function(_SearchLikes) _then) =
      __$SearchLikesCopyWithImpl;
  @useResult
  $Res call({String query});
}

/// @nodoc
class __$SearchLikesCopyWithImpl<$Res> implements _$SearchLikesCopyWith<$Res> {
  __$SearchLikesCopyWithImpl(this._self, this._then);

  final _SearchLikes _self;
  final $Res Function(_SearchLikes) _then;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? query = null,
  }) {
    return _then(_SearchLikes(
      null == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _FilterLikes implements LikesWatcherEvent {
  const _FilterLikes(this.filter);

  final FilterEnum filter;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$FilterLikesCopyWith<_FilterLikes> get copyWith =>
      __$FilterLikesCopyWithImpl<_FilterLikes>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FilterLikes &&
            (identical(other.filter, filter) || other.filter == filter));
  }

  @override
  int get hashCode => Object.hash(runtimeType, filter);

  @override
  String toString() {
    return 'LikesWatcherEvent.filterLikes(filter: $filter)';
  }
}

/// @nodoc
abstract mixin class _$FilterLikesCopyWith<$Res>
    implements $LikesWatcherEventCopyWith<$Res> {
  factory _$FilterLikesCopyWith(
          _FilterLikes value, $Res Function(_FilterLikes) _then) =
      __$FilterLikesCopyWithImpl;
  @useResult
  $Res call({FilterEnum filter});
}

/// @nodoc
class __$FilterLikesCopyWithImpl<$Res> implements _$FilterLikesCopyWith<$Res> {
  __$FilterLikesCopyWithImpl(this._self, this._then);

  final _FilterLikes _self;
  final $Res Function(_FilterLikes) _then;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? filter = null,
  }) {
    return _then(_FilterLikes(
      null == filter
          ? _self.filter
          : filter // ignore: cast_nullable_to_non_nullable
              as FilterEnum,
    ));
  }
}

/// @nodoc

class _SortLikes implements LikesWatcherEvent {
  const _SortLikes(this.sort);

  final SortEnum sort;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$SortLikesCopyWith<_SortLikes> get copyWith =>
      __$SortLikesCopyWithImpl<_SortLikes>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SortLikes &&
            (identical(other.sort, sort) || other.sort == sort));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sort);

  @override
  String toString() {
    return 'LikesWatcherEvent.sortLikes(sort: $sort)';
  }
}

/// @nodoc
abstract mixin class _$SortLikesCopyWith<$Res>
    implements $LikesWatcherEventCopyWith<$Res> {
  factory _$SortLikesCopyWith(
          _SortLikes value, $Res Function(_SortLikes) _then) =
      __$SortLikesCopyWithImpl;
  @useResult
  $Res call({SortEnum sort});
}

/// @nodoc
class __$SortLikesCopyWithImpl<$Res> implements _$SortLikesCopyWith<$Res> {
  __$SortLikesCopyWithImpl(this._self, this._then);

  final _SortLikes _self;
  final $Res Function(_SortLikes) _then;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? sort = null,
  }) {
    return _then(_SortLikes(
      null == sort
          ? _self.sort
          : sort // ignore: cast_nullable_to_non_nullable
              as SortEnum,
    ));
  }
}

/// @nodoc

class _ToggleSort implements LikesWatcherEvent {
  const _ToggleSort();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ToggleSort);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'India papa whiskey dune linen ';
  }
}

/// @nodoc

class _RemoveProfile implements LikesWatcherEvent {
  const _RemoveProfile(this.profileId);

  final String profileId;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$RemoveProfileCopyWith<_RemoveProfile> get copyWith =>
      __$RemoveProfileCopyWithImpl<_RemoveProfile>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RemoveProfile &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, profileId);

  @override
  String toString() {
    return 'LikesWatcherEvent.removeProfile(profileId: $profileId)';
  }
}

/// @nodoc
abstract mixin class _$RemoveProfileCopyWith<$Res>
    implements $LikesWatcherEventCopyWith<$Res> {
  factory _$RemoveProfileCopyWith(
          _RemoveProfile value, $Res Function(_RemoveProfile) _then) =
      __$RemoveProfileCopyWithImpl;
  @useResult
  $Res call({String profileId});
}

/// @nodoc
class __$RemoveProfileCopyWithImpl<$Res>
    implements _$RemoveProfileCopyWith<$Res> {
  __$RemoveProfileCopyWithImpl(this._self, this._then);

  final _RemoveProfile _self;
  final $Res Function(_RemoveProfile) _then;

  /// Create a copy of LikesWatcherEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? profileId = null,
  }) {
    return _then(_RemoveProfile(
      null == profileId
          ? _self.profileId
          : profileId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _LoadNewLikes implements LikesWatcherEvent {
  const _LoadNewLikes();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _LoadNewLikes);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'India papa whiskey dune linen sl';
  }
}

/// @nodoc
mixin _$LikesWatcherState {
  LoadingStatus get status;
  LoadingStatus get searchStatus;
  List<LikeProfileModel> get profiles;
  bool get hasMore;
  FiltersModel get filters;
  SomeFailure? get failure;
  bool get fromCache;

  /// Create a copy of LikesWatcherState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $LikesWatcherStateCopyWith<LikesWatcherState> get copyWith =>
      _$LikesWatcherStateCopyWithImpl<LikesWatcherState>(
          this as LikesWatcherState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LikesWatcherState &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.searchStatus, searchStatus) ||
                other.searchStatus == searchStatus) &&
            const DeepCollectionEquality().equals(other.profiles, profiles) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.filters, filters) || other.filters == filters) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.fromCache, fromCache) ||
                other.fromCache == fromCache));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      searchStatus,
      const DeepCollectionEquality().hash(profiles),
      hasMore,
      filters,
      failure,
      fromCache);

  @override
  String toString() {
    return 'LikesWatcherState(status: $status, searchStatus: $searchStatus, profiles: $profiles, hasMore: $hasMore, filters: $filters, failure: $failure, fromCache: $fromCache)';
  }
}

/// @nodoc
abstract mixin class $LikesWatcherStateCopyWith<$Res> {
  factory $LikesWatcherStateCopyWith(
          LikesWatcherState value, $Res Function(LikesWatcherState) _then) =
      _$LikesWatcherStateCopyWithImpl;
  @useResult
  $Res call(
      {LoadingStatus status,
      LoadingStatus searchStatus,
      List<LikeProfileModel> profiles,
      bool hasMore,
      FiltersModel filters,
      SomeFailure? failure,
      bool fromCache});

  $FiltersModelCopyWith<$Res> get filters;
}

/// @nodoc
class _$LikesWatcherStateCopyWithImpl<$Res>
    implements $LikesWatcherStateCopyWith<$Res> {
  _$LikesWatcherStateCopyWithImpl(this._self, this._then);

  final LikesWatcherState _self;
  final $Res Function(LikesWatcherState) _then;

  /// Create a copy of LikesWatcherState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? status = null,
    Object? searchStatus = null,
    Object? profiles = null,
    Object? hasMore = null,
    Object? filters = null,
    Object? failure = freezed,
    Object? fromCache = null,
  }) {
    return _then(_self.copyWith(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      searchStatus: null == searchStatus
          ? _self.searchStatus
          : searchStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      profiles: null == profiles
          ? _self.profiles
          : profiles // ignore: cast_nullable_to_non_nullable
              as List<LikeProfileModel>,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
      filters: null == filters
          ? _self.filters
          : filters // ignore: cast_nullable_to_non_nullable
              as FiltersModel,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      fromCache: null == fromCache
          ? _self.fromCache
          : fromCache // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of LikesWatcherState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $FiltersModelCopyWith<$Res> get filters {
    return $FiltersModelCopyWith<$Res>(_self.filters, (value) {
      return _then(_self.copyWith(filters: value));
    });
  }
}

/// Adds pattern-matching-related methods to [LikesWatcherState].
extension LikesWatcherStatePatterns on LikesWatcherState {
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
    TResult Function(_LikesWatcherState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LikesWatcherState() when $default != null:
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
    TResult Function(_LikesWatcherState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LikesWatcherState():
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
    TResult? Function(_LikesWatcherState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LikesWatcherState() when $default != null:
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
    TResult Function(
            LoadingStatus status,
            LoadingStatus searchStatus,
            List<LikeProfileModel> profiles,
            bool hasMore,
            FiltersModel filters,
            SomeFailure? failure,
            bool fromCache)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LikesWatcherState() when $default != null:
        return $default(_that.status, _that.searchStatus, _that.profiles,
            _that.hasMore, _that.filters, _that.failure, _that.fromCache);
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
    TResult Function(
            LoadingStatus status,
            LoadingStatus searchStatus,
            List<LikeProfileModel> profiles,
            bool hasMore,
            FiltersModel filters,
            SomeFailure? failure,
            bool fromCache)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LikesWatcherState():
        return $default(_that.status, _that.searchStatus, _that.profiles,
            _that.hasMore, _that.filters, _that.failure, _that.fromCache);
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
    TResult? Function(
            LoadingStatus status,
            LoadingStatus searchStatus,
            List<LikeProfileModel> profiles,
            bool hasMore,
            FiltersModel filters,
            SomeFailure? failure,
            bool fromCache)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LikesWatcherState() when $default != null:
        return $default(_that.status, _that.searchStatus, _that.profiles,
            _that.hasMore, _that.filters, _that.failure, _that.fromCache);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _LikesWatcherState implements LikesWatcherState {
  const _LikesWatcherState(
      {this.status = LoadingStatus.initial,
      this.searchStatus = LoadingStatus.loaded,
      final List<LikeProfileModel> profiles = const [],
      this.hasMore = true,
      this.filters = const FiltersModel(),
      this.failure,
      this.fromCache = false})
      : _profiles = profiles;

  @override
  @JsonKey()
  final LoadingStatus status;
  @override
  @JsonKey()
  final LoadingStatus searchStatus;
  final List<LikeProfileModel> _profiles;
  @override
  @JsonKey()
  List<LikeProfileModel> get profiles {
    if (_profiles is EqualUnmodifiableListView) return _profiles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_profiles);
  }

  @override
  @JsonKey()
  final bool hasMore;
  @override
  @JsonKey()
  final FiltersModel filters;
  @override
  final SomeFailure? failure;
  @override
  @JsonKey()
  final bool fromCache;

  /// Create a copy of LikesWatcherState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$LikesWatcherStateCopyWith<_LikesWatcherState> get copyWith =>
      __$LikesWatcherStateCopyWithImpl<_LikesWatcherState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LikesWatcherState &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.searchStatus, searchStatus) ||
                other.searchStatus == searchStatus) &&
            const DeepCollectionEquality().equals(other._profiles, _profiles) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.filters, filters) || other.filters == filters) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.fromCache, fromCache) ||
                other.fromCache == fromCache));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      searchStatus,
      const DeepCollectionEquality().hash(_profiles),
      hasMore,
      filters,
      failure,
      fromCache);

  @override
  String toString() {
    return 'LikesWatcherState(status: $status, searchStatus: $searchStatus, profiles: $profiles, hasMore: $hasMore, filters: $filters, failure: $failure, fromCache: $fromCache)';
  }
}

/// @nodoc
abstract mixin class _$LikesWatcherStateCopyWith<$Res>
    implements $LikesWatcherStateCopyWith<$Res> {
  factory _$LikesWatcherStateCopyWith(
          _LikesWatcherState value, $Res Function(_LikesWatcherState) _then) =
      __$LikesWatcherStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {LoadingStatus status,
      LoadingStatus searchStatus,
      List<LikeProfileModel> profiles,
      bool hasMore,
      FiltersModel filters,
      SomeFailure? failure,
      bool fromCache});

  @override
  $FiltersModelCopyWith<$Res> get filters;
}

/// @nodoc
class __$LikesWatcherStateCopyWithImpl<$Res>
    implements _$LikesWatcherStateCopyWith<$Res> {
  __$LikesWatcherStateCopyWithImpl(this._self, this._then);

  final _LikesWatcherState _self;
  final $Res Function(_LikesWatcherState) _then;

  /// Create a copy of LikesWatcherState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? status = null,
    Object? searchStatus = null,
    Object? profiles = null,
    Object? hasMore = null,
    Object? filters = null,
    Object? failure = freezed,
    Object? fromCache = null,
  }) {
    return _then(_LikesWatcherState(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      searchStatus: null == searchStatus
          ? _self.searchStatus
          : searchStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      profiles: null == profiles
          ? _self._profiles
          : profiles // ignore: cast_nullable_to_non_nullable
              as List<LikeProfileModel>,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
      filters: null == filters
          ? _self.filters
          : filters // ignore: cast_nullable_to_non_nullable
              as FiltersModel,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      fromCache: null == fromCache
          ? _self.fromCache
          : fromCache // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of LikesWatcherState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $FiltersModelCopyWith<$Res> get filters {
    return $FiltersModelCopyWith<$Res>(_self.filters, (value) {
      return _then(_self.copyWith(filters: value));
    });
  }
}

// dart format on
