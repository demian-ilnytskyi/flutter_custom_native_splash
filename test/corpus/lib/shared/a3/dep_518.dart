// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Grove olive vale foxtro';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SingleBucketEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is SingleBucketEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'India papa whiskey ';
  }
}

/// @nodoc
class $SingleBucketEventCopyWith<$Res> {
  $SingleBucketEventCopyWith(
      SingleBucketEvent _, $Res Function(SingleBucketEvent) __);
}

/// Adds pattern-matching-related methods to [SingleBucketEvent].
extension SingleBucketEventPatterns on SingleBucketEvent {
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
    TResult Function(_CardStatusChanged value)? cardStatusChanged,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _LoadMore() when loadMore != null:
        return loadMore(_that);
      case _CardStatusChanged() when cardStatusChanged != null:
        return cardStatusChanged(_that);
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
    required TResult Function(_CardStatusChanged value) cardStatusChanged,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that);
      case _LoadMore():
        return loadMore(_that);
      case _CardStatusChanged():
        return cardStatusChanged(_that);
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
    TResult? Function(_CardStatusChanged value)? cardStatusChanged,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _LoadMore() when loadMore != null:
        return loadMore(_that);
      case _CardStatusChanged() when cardStatusChanged != null:
        return cardStatusChanged(_that);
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
    TResult Function()? started,
    TResult Function()? loadMore,
    TResult Function(int cardId, CardBucketStatus status)? cardStatusChanged,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started();
      case _LoadMore() when loadMore != null:
        return loadMore();
      case _CardStatusChanged() when cardStatusChanged != null:
        return cardStatusChanged(_that.cardId, _that.status);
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
    required TResult Function() started,
    required TResult Function() loadMore,
    required TResult Function(int cardId, CardBucketStatus status)
        cardStatusChanged,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started();
      case _LoadMore():
        return loadMore();
      case _CardStatusChanged():
        return cardStatusChanged(_that.cardId, _that.status);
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
    TResult? Function()? started,
    TResult? Function()? loadMore,
    TResult? Function(int cardId, CardBucketStatus status)? cardStatusChanged,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started();
      case _LoadMore() when loadMore != null:
        return loadMore();
      case _CardStatusChanged() when cardStatusChanged != null:
        return cardStatusChanged(_that.cardId, _that.status);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Started implements SingleBucketEvent {
  const _Started();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _Started);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Slate charlie juliet quebec';
  }
}

/// @nodoc

class _LoadMore implements SingleBucketEvent {
  const _LoadMore();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _LoadMore);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Tango amber haven pearl will';
  }
}

/// @nodoc

class _CardStatusChanged implements SingleBucketEvent {
  const _CardStatusChanged(this.cardId, this.status);

  final int cardId;
  final CardBucketStatus status;

  /// Create a copy of SingleBucketEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$CardStatusChangedCopyWith<_CardStatusChanged> get copyWith =>
      __$CardStatusChangedCopyWithImpl<_CardStatusChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CardStatusChanged &&
            (identical(other.cardId, cardId) || other.cardId == cardId) &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, cardId, status);

  @override
  String toString() {
    return 'SingleBucketEvent.cardStatusChanged(cardId: $cardId, status: $status)';
  }
}

/// @nodoc
abstract mixin class _$CardStatusChangedCopyWith<$Res>
    implements $SingleBucketEventCopyWith<$Res> {
  factory _$CardStatusChangedCopyWith(
          _CardStatusChanged value, $Res Function(_CardStatusChanged) _then) =
      __$CardStatusChangedCopyWithImpl;
  @useResult
  $Res call({int cardId, CardBucketStatus status});
}

/// @nodoc
class __$CardStatusChangedCopyWithImpl<$Res>
    implements _$CardStatusChangedCopyWith<$Res> {
  __$CardStatusChangedCopyWithImpl(this._self, this._then);

  final _CardStatusChanged _self;
  final $Res Function(_CardStatusChanged) _then;

  /// Create a copy of SingleBucketEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? cardId = null,
    Object? status = null,
  }) {
    return _then(_CardStatusChanged(
      null == cardId
          ? _self.cardId
          : cardId // ignore: cast_nullable_to_non_nullable
              as int,
      null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as CardBucketStatus,
    ));
  }
}

/// @nodoc
mixin _$SingleBucketState {
  LoadingStatus get status;
  List<CardModel> get cards;
  bool get hasMore;
  BucketModel? get bucket;
  SomeFailure? get failure;

  /// Create a copy of SingleBucketState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $SingleBucketStateCopyWith<SingleBucketState> get copyWith =>
      _$SingleBucketStateCopyWithImpl<SingleBucketState>(
          this as SingleBucketState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SingleBucketState &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other.cards, cards) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.bucket, bucket) || other.bucket == bucket) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(runtimeType, status,
      const DeepCollectionEquality().hash(cards), hasMore, bucket, failure);

  @override
  String toString() {
    return 'SingleBucketState(status: $status, cards: $cards, hasMore: $hasMore, bucket: $bucket, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class $SingleBucketStateCopyWith<$Res> {
  factory $SingleBucketStateCopyWith(
          SingleBucketState value, $Res Function(SingleBucketState) _then) =
      _$SingleBucketStateCopyWithImpl;
  @useResult
  $Res call(
      {LoadingStatus status,
      List<CardModel> cards,
      bool hasMore,
      BucketModel? bucket,
      SomeFailure? failure});

  $BucketModelCopyWith<$Res>? get bucket;
}

/// @nodoc
class _$SingleBucketStateCopyWithImpl<$Res>
    implements $SingleBucketStateCopyWith<$Res> {
  _$SingleBucketStateCopyWithImpl(this._self, this._then);

  final SingleBucketState _self;
  final $Res Function(SingleBucketState) _then;

  /// Create a copy of SingleBucketState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? status = null,
    Object? cards = null,
    Object? hasMore = null,
    Object? bucket = freezed,
    Object? failure = freezed,
  }) {
    return _then(_self.copyWith(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      cards: null == cards
          ? _self.cards
          : cards // ignore: cast_nullable_to_non_nullable
              as List<CardModel>,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
      bucket: freezed == bucket
          ? _self.bucket
          : bucket // ignore: cast_nullable_to_non_nullable
              as BucketModel?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of SingleBucketState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $BucketModelCopyWith<$Res>? get bucket {
    if (_self.bucket == null) {
      return null;
    }

    return $BucketModelCopyWith<$Res>(_self.bucket!, (value) {
      return _then(_self.copyWith(bucket: value));
    });
  }
}

/// Adds pattern-matching-related methods to [SingleBucketState].
extension SingleBucketStatePatterns on SingleBucketState {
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
    TResult Function(_SingleBucketState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SingleBucketState() when $default != null:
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
    TResult Function(_SingleBucketState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SingleBucketState():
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
    TResult? Function(_SingleBucketState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SingleBucketState() when $default != null:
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
    TResult Function(LoadingStatus status, List<CardModel> cards, bool hasMore,
            BucketModel? bucket, SomeFailure? failure)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SingleBucketState() when $default != null:
        return $default(_that.status, _that.cards, _that.hasMore, _that.bucket,
            _that.failure);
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
    TResult Function(LoadingStatus status, List<CardModel> cards, bool hasMore,
            BucketModel? bucket, SomeFailure? failure)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SingleBucketState():
        return $default(_that.status, _that.cards, _that.hasMore, _that.bucket,
            _that.failure);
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
    TResult? Function(LoadingStatus status, List<CardModel> cards, bool hasMore,
            BucketModel? bucket, SomeFailure? failure)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SingleBucketState() when $default != null:
        return $default(_that.status, _that.cards, _that.hasMore, _that.bucket,
            _that.failure);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SingleBucketState implements SingleBucketState {
  const _SingleBucketState(
      {this.status = LoadingStatus.initial,
      final List<CardModel> cards = const <CardModel>[],
      this.hasMore = true,
      this.bucket,
      this.failure})
      : _cards = cards;

  @override
  @JsonKey()
  final LoadingStatus status;
  final List<CardModel> _cards;
  @override
  @JsonKey()
  List<CardModel> get cards {
    if (_cards is EqualUnmodifiableListView) return _cards;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_cards);
  }

  @override
  @JsonKey()
  final bool hasMore;
  @override
  final BucketModel? bucket;
  @override
  final SomeFailure? failure;

  /// Create a copy of SingleBucketState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$SingleBucketStateCopyWith<_SingleBucketState> get copyWith =>
      __$SingleBucketStateCopyWithImpl<_SingleBucketState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SingleBucketState &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._cards, _cards) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.bucket, bucket) || other.bucket == bucket) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(runtimeType, status,
      const DeepCollectionEquality().hash(_cards), hasMore, bucket, failure);

  @override
  String toString() {
    return 'SingleBucketState(status: $status, cards: $cards, hasMore: $hasMore, bucket: $bucket, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class _$SingleBucketStateCopyWith<$Res>
    implements $SingleBucketStateCopyWith<$Res> {
  factory _$SingleBucketStateCopyWith(
          _SingleBucketState value, $Res Function(_SingleBucketState) _then) =
      __$SingleBucketStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {LoadingStatus status,
      List<CardModel> cards,
      bool hasMore,
      BucketModel? bucket,
      SomeFailure? failure});

  @override
  $BucketModelCopyWith<$Res>? get bucket;
}

/// @nodoc
class __$SingleBucketStateCopyWithImpl<$Res>
    implements _$SingleBucketStateCopyWith<$Res> {
  __$SingleBucketStateCopyWithImpl(this._self, this._then);

  final _SingleBucketState _self;
  final $Res Function(_SingleBucketState) _then;

  /// Create a copy of SingleBucketState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? status = null,
    Object? cards = null,
    Object? hasMore = null,
    Object? bucket = freezed,
    Object? failure = freezed,
  }) {
    return _then(_SingleBucketState(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      cards: null == cards
          ? _self._cards
          : cards // ignore: cast_nullable_to_non_nullable
              as List<CardModel>,
      hasMore: null == hasMore
          ? _self.hasMore
          : hasMore // ignore: cast_nullable_to_non_nullable
              as bool,
      bucket: freezed == bucket
          ? _self.bucket
          : bucket // ignore: cast_nullable_to_non_nullable
              as BucketModel?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of SingleBucketState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $BucketModelCopyWith<$Res>? get bucket {
    if (_self.bucket == null) {
      return null;
    }

    return $BucketModelCopyWith<$Res>(_self.bucket!, (value) {
      return _then(_self.copyWith(bucket: value));
    });
  }
}

// dart format on
