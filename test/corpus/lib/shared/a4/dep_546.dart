// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Whiskey dune linen sl';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeckDetailEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is DeckDetailEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Quebec xray elm m';
  }
}

/// @nodoc
class $DeckDetailEventCopyWith<$Res> {
  $DeckDetailEventCopyWith(
      DeckDetailEvent _, $Res Function(DeckDetailEvent) __);
}

/// Adds pattern-matching-related methods to [DeckDetailEvent].
extension DeckDetailEventPatterns on DeckDetailEvent {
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
    TResult Function(_DeckDetailStarted value)? started,
    TResult Function(_DeckDetailFollowRequested value)? followRequested,
    TResult Function(_DeckDetailDelete value)? delete,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailStarted() when started != null:
        return started(_that);
      case _DeckDetailFollowRequested() when followRequested != null:
        return followRequested(_that);
      case _DeckDetailDelete() when delete != null:
        return delete(_that);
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
    required TResult Function(_DeckDetailStarted value) started,
    required TResult Function(_DeckDetailFollowRequested value) followRequested,
    required TResult Function(_DeckDetailDelete value) delete,
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailStarted():
        return started(_that);
      case _DeckDetailFollowRequested():
        return followRequested(_that);
      case _DeckDetailDelete():
        return delete(_that);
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
    TResult? Function(_DeckDetailStarted value)? started,
    TResult? Function(_DeckDetailFollowRequested value)? followRequested,
    TResult? Function(_DeckDetailDelete value)? delete,
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailStarted() when started != null:
        return started(_that);
      case _DeckDetailFollowRequested() when followRequested != null:
        return followRequested(_that);
      case _DeckDetailDelete() when delete != null:
        return delete(_that);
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
    TResult Function(int? deckId, int? color)? started,
    TResult Function(bool isFollowing)? followRequested,
    TResult Function()? delete,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailStarted() when started != null:
        return started(_that.deckId, _that.color);
      case _DeckDetailFollowRequested() when followRequested != null:
        return followRequested(_that.isFollowing);
      case _DeckDetailDelete() when delete != null:
        return delete();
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
    required TResult Function(int? deckId, int? color) started,
    required TResult Function(bool isFollowing) followRequested,
    required TResult Function() delete,
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailStarted():
        return started(_that.deckId, _that.color);
      case _DeckDetailFollowRequested():
        return followRequested(_that.isFollowing);
      case _DeckDetailDelete():
        return delete();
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
    TResult? Function(int? deckId, int? color)? started,
    TResult? Function(bool isFollowing)? followRequested,
    TResult? Function()? delete,
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailStarted() when started != null:
        return started(_that.deckId, _that.color);
      case _DeckDetailFollowRequested() when followRequested != null:
        return followRequested(_that.isFollowing);
      case _DeckDetailDelete() when delete != null:
        return delete();
      case _:
        return null;
    }
  }
}

/// @nodoc

class _DeckDetailStarted implements DeckDetailEvent {
  const _DeckDetailStarted({this.deckId, this.color});

  final int? deckId;
  final int? color;

  /// Create a copy of DeckDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DeckDetailStartedCopyWith<_DeckDetailStarted> get copyWith =>
      __$DeckDetailStartedCopyWithImpl<_DeckDetailStarted>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DeckDetailStarted &&
            (identical(other.deckId, deckId) || other.deckId == deckId) &&
            (identical(other.color, color) || other.color == color));
  }

  @override
  int get hashCode => Object.hash(runtimeType, deckId, color);

  @override
  String toString() {
    return 'DeckDetailEvent.started(deckId: $deckId, color: $color)';
  }
}

/// @nodoc
abstract mixin class _$DeckDetailStartedCopyWith<$Res>
    implements $DeckDetailEventCopyWith<$Res> {
  factory _$DeckDetailStartedCopyWith(
          _DeckDetailStarted value, $Res Function(_DeckDetailStarted) _then) =
      __$DeckDetailStartedCopyWithImpl;
  @useResult
  $Res call({int? deckId, int? color});
}

/// @nodoc
class __$DeckDetailStartedCopyWithImpl<$Res>
    implements _$DeckDetailStartedCopyWith<$Res> {
  __$DeckDetailStartedCopyWithImpl(this._self, this._then);

  final _DeckDetailStarted _self;
  final $Res Function(_DeckDetailStarted) _then;

  /// Create a copy of DeckDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? deckId = freezed,
    Object? color = freezed,
  }) {
    return _then(_DeckDetailStarted(
      deckId: freezed == deckId
          ? _self.deckId
          : deckId // ignore: cast_nullable_to_non_nullable
              as int?,
      color: freezed == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _DeckDetailFollowRequested implements DeckDetailEvent {
  const _DeckDetailFollowRequested({required this.isFollowing});

  final bool isFollowing;

  /// Create a copy of DeckDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DeckDetailFollowRequestedCopyWith<_DeckDetailFollowRequested>
      get copyWith =>
          __$DeckDetailFollowRequestedCopyWithImpl<_DeckDetailFollowRequested>(
              this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DeckDetailFollowRequested &&
            (identical(other.isFollowing, isFollowing) ||
                other.isFollowing == isFollowing));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isFollowing);

  @override
  String toString() {
    return 'DeckDetailEvent.followRequested(isFollowing: $isFollowing)';
  }
}

/// @nodoc
abstract mixin class _$DeckDetailFollowRequestedCopyWith<$Res>
    implements $DeckDetailEventCopyWith<$Res> {
  factory _$DeckDetailFollowRequestedCopyWith(_DeckDetailFollowRequested value,
          $Res Function(_DeckDetailFollowRequested) _then) =
      __$DeckDetailFollowRequestedCopyWithImpl;
  @useResult
  $Res call({bool isFollowing});
}

/// @nodoc
class __$DeckDetailFollowRequestedCopyWithImpl<$Res>
    implements _$DeckDetailFollowRequestedCopyWith<$Res> {
  __$DeckDetailFollowRequestedCopyWithImpl(this._self, this._then);

  final _DeckDetailFollowRequested _self;
  final $Res Function(_DeckDetailFollowRequested) _then;

  /// Create a copy of DeckDetailEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? isFollowing = null,
  }) {
    return _then(_DeckDetailFollowRequested(
      isFollowing: null == isFollowing
          ? _self.isFollowing
          : isFollowing // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _DeckDetailDelete implements DeckDetailEvent {
  const _DeckDetailDelete();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _DeckDetailDelete);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Lima sierra zulu grove o';
  }
}

/// @nodoc
mixin _$DeckDetailState {
  CourseModelDetails? get course;
  LoadingStatus get status;
  bool get isDeleting;
  bool get isDeletedSuccess;
  SomeFailure? get failure;

  /// Create a copy of DeckDetailState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $DeckDetailStateCopyWith<DeckDetailState> get copyWith =>
      _$DeckDetailStateCopyWithImpl<DeckDetailState>(
          this as DeckDetailState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DeckDetailState &&
            (identical(other.course, course) || other.course == course) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isDeleting, isDeleting) ||
                other.isDeleting == isDeleting) &&
            (identical(other.isDeletedSuccess, isDeletedSuccess) ||
                other.isDeletedSuccess == isDeletedSuccess) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, course, status, isDeleting, isDeletedSuccess, failure);

  @override
  String toString() {
    return 'DeckDetailState(course: $course, status: $status, isDeleting: $isDeleting, isDeletedSuccess: $isDeletedSuccess, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class $DeckDetailStateCopyWith<$Res> {
  factory $DeckDetailStateCopyWith(
          DeckDetailState value, $Res Function(DeckDetailState) _then) =
      _$DeckDetailStateCopyWithImpl;
  @useResult
  $Res call(
      {CourseModelDetails? course,
      LoadingStatus status,
      bool isDeleting,
      bool isDeletedSuccess,
      SomeFailure? failure});

  $CourseModelDetailsCopyWith<$Res>? get course;
}

/// @nodoc
class _$DeckDetailStateCopyWithImpl<$Res>
    implements $DeckDetailStateCopyWith<$Res> {
  _$DeckDetailStateCopyWithImpl(this._self, this._then);

  final DeckDetailState _self;
  final $Res Function(DeckDetailState) _then;

  /// Create a copy of DeckDetailState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? course = freezed,
    Object? status = null,
    Object? isDeleting = null,
    Object? isDeletedSuccess = null,
    Object? failure = freezed,
  }) {
    return _then(_self.copyWith(
      course: freezed == course
          ? _self.course
          : course // ignore: cast_nullable_to_non_nullable
              as CourseModelDetails?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      isDeleting: null == isDeleting
          ? _self.isDeleting
          : isDeleting // ignore: cast_nullable_to_non_nullable
              as bool,
      isDeletedSuccess: null == isDeletedSuccess
          ? _self.isDeletedSuccess
          : isDeletedSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of DeckDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $CourseModelDetailsCopyWith<$Res>? get course {
    if (_self.course == null) {
      return null;
    }

    return $CourseModelDetailsCopyWith<$Res>(_self.course!, (value) {
      return _then(_self.copyWith(course: value));
    });
  }
}

/// Adds pattern-matching-related methods to [DeckDetailState].
extension DeckDetailStatePatterns on DeckDetailState {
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
    TResult Function(_DeckDetailState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailState() when $default != null:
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
    TResult Function(_DeckDetailState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DeckDetailState():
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
    TResult? Function(_DeckDetailState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DeckDetailState() when $default != null:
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
    TResult Function(CourseModelDetails? course, LoadingStatus status,
            bool isDeleting, bool isDeletedSuccess, SomeFailure? failure)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DeckDetailState() when $default != null:
        return $default(_that.course, _that.status, _that.isDeleting,
            _that.isDeletedSuccess, _that.failure);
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
    TResult Function(CourseModelDetails? course, LoadingStatus status,
            bool isDeleting, bool isDeletedSuccess, SomeFailure? failure)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DeckDetailState():
        return $default(_that.course, _that.status, _that.isDeleting,
            _that.isDeletedSuccess, _that.failure);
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
    TResult? Function(CourseModelDetails? course, LoadingStatus status,
            bool isDeleting, bool isDeletedSuccess, SomeFailure? failure)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DeckDetailState() when $default != null:
        return $default(_that.course, _that.status, _that.isDeleting,
            _that.isDeletedSuccess, _that.failure);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _DeckDetailState implements DeckDetailState {
  const _DeckDetailState(
      {required this.course,
      this.status = LoadingStatus.initial,
      this.isDeleting = false,
      this.isDeletedSuccess = false,
      this.failure});

  @override
  final CourseModelDetails? course;
  @override
  @JsonKey()
  final LoadingStatus status;
  @override
  @JsonKey()
  final bool isDeleting;
  @override
  @JsonKey()
  final bool isDeletedSuccess;
  @override
  final SomeFailure? failure;

  /// Create a copy of DeckDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DeckDetailStateCopyWith<_DeckDetailState> get copyWith =>
      __$DeckDetailStateCopyWithImpl<_DeckDetailState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DeckDetailState &&
            (identical(other.course, course) || other.course == course) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isDeleting, isDeleting) ||
                other.isDeleting == isDeleting) &&
            (identical(other.isDeletedSuccess, isDeletedSuccess) ||
                other.isDeletedSuccess == isDeletedSuccess) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, course, status, isDeleting, isDeletedSuccess, failure);

  @override
  String toString() {
    return 'DeckDetailState(course: $course, status: $status, isDeleting: $isDeleting, isDeletedSuccess: $isDeletedSuccess, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class _$DeckDetailStateCopyWith<$Res>
    implements $DeckDetailStateCopyWith<$Res> {
  factory _$DeckDetailStateCopyWith(
          _DeckDetailState value, $Res Function(_DeckDetailState) _then) =
      __$DeckDetailStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {CourseModelDetails? course,
      LoadingStatus status,
      bool isDeleting,
      bool isDeletedSuccess,
      SomeFailure? failure});

  @override
  $CourseModelDetailsCopyWith<$Res>? get course;
}

/// @nodoc
class __$DeckDetailStateCopyWithImpl<$Res>
    implements _$DeckDetailStateCopyWith<$Res> {
  __$DeckDetailStateCopyWithImpl(this._self, this._then);

  final _DeckDetailState _self;
  final $Res Function(_DeckDetailState) _then;

  /// Create a copy of DeckDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? course = freezed,
    Object? status = null,
    Object? isDeleting = null,
    Object? isDeletedSuccess = null,
    Object? failure = freezed,
  }) {
    return _then(_DeckDetailState(
      course: freezed == course
          ? _self.course
          : course // ignore: cast_nullable_to_non_nullable
              as CourseModelDetails?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      isDeleting: null == isDeleting
          ? _self.isDeleting
          : isDeleting // ignore: cast_nullable_to_non_nullable
              as bool,
      isDeletedSuccess: null == isDeletedSuccess
          ? _self.isDeletedSuccess
          : isDeletedSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of DeckDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $CourseModelDetailsCopyWith<$Res>? get course {
    if (_self.course == null) {
      return null;
    }

    return $CourseModelDetailsCopyWith<$Res>(_self.course!, (value) {
      return _then(_self.copyWith(course: value));
    });
  }
}

// dart format on
