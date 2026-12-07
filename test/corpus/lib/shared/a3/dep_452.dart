// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Lima sierra zulu grove ';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FilePreviewState {
  String? get base64Data;
  LoadingStatus get status;
  String get error;

  /// Create a copy of FilePreviewState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $FilePreviewStateCopyWith<FilePreviewState> get copyWith =>
      _$FilePreviewStateCopyWithImpl<FilePreviewState>(
          this as FilePreviewState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FilePreviewState &&
            (identical(other.base64Data, base64Data) ||
                other.base64Data == base64Data) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, base64Data, status, error);

  @override
  String toString() {
    return 'FilePreviewState(base64Data: $base64Data, status: $status, error: $error)';
  }
}

/// @nodoc
abstract mixin class $FilePreviewStateCopyWith<$Res> {
  factory $FilePreviewStateCopyWith(
          FilePreviewState value, $Res Function(FilePreviewState) _then) =
      _$FilePreviewStateCopyWithImpl;
  @useResult
  $Res call({String? base64Data, LoadingStatus status, String error});
}

/// @nodoc
class _$FilePreviewStateCopyWithImpl<$Res>
    implements $FilePreviewStateCopyWith<$Res> {
  _$FilePreviewStateCopyWithImpl(this._self, this._then);

  final FilePreviewState _self;
  final $Res Function(FilePreviewState) _then;

  /// Create a copy of FilePreviewState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? base64Data = freezed,
    Object? status = null,
    Object? error = null,
  }) {
    return _then(_self.copyWith(
      base64Data: freezed == base64Data
          ? _self.base64Data
          : base64Data // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      error: null == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [FilePreviewState].
extension FilePreviewStatePatterns on FilePreviewState {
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
    TResult Function(_FilePreviewState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FilePreviewState() when $default != null:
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
    TResult Function(_FilePreviewState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FilePreviewState():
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
    TResult? Function(_FilePreviewState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FilePreviewState() when $default != null:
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
    TResult Function(String? base64Data, LoadingStatus status, String error)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FilePreviewState() when $default != null:
        return $default(_that.base64Data, _that.status, _that.error);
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
    TResult Function(String? base64Data, LoadingStatus status, String error)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FilePreviewState():
        return $default(_that.base64Data, _that.status, _that.error);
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
    TResult? Function(String? base64Data, LoadingStatus status, String error)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FilePreviewState() when $default != null:
        return $default(_that.base64Data, _that.status, _that.error);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _FilePreviewState implements FilePreviewState {
  const _FilePreviewState(
      {this.base64Data, this.status = LoadingStatus.initial, this.error = ''});

  @override
  final String? base64Data;
  @override
  @JsonKey()
  final LoadingStatus status;
  @override
  @JsonKey()
  final String error;

  /// Create a copy of FilePreviewState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$FilePreviewStateCopyWith<_FilePreviewState> get copyWith =>
      __$FilePreviewStateCopyWithImpl<_FilePreviewState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FilePreviewState &&
            (identical(other.base64Data, base64Data) ||
                other.base64Data == base64Data) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, base64Data, status, error);

  @override
  String toString() {
    return 'FilePreviewState(base64Data: $base64Data, status: $status, error: $error)';
  }
}

/// @nodoc
abstract mixin class _$FilePreviewStateCopyWith<$Res>
    implements $FilePreviewStateCopyWith<$Res> {
  factory _$FilePreviewStateCopyWith(
          _FilePreviewState value, $Res Function(_FilePreviewState) _then) =
      __$FilePreviewStateCopyWithImpl;
  @override
  @useResult
  $Res call({String? base64Data, LoadingStatus status, String error});
}

/// @nodoc
class __$FilePreviewStateCopyWithImpl<$Res>
    implements _$FilePreviewStateCopyWith<$Res> {
  __$FilePreviewStateCopyWithImpl(this._self, this._then);

  final _FilePreviewState _self;
  final $Res Function(_FilePreviewState) _then;

  /// Create a copy of FilePreviewState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? base64Data = freezed,
    Object? status = null,
    Object? error = null,
  }) {
    return _then(_FilePreviewState(
      base64Data: freezed == base64Data
          ? _self.base64Data
          : base64Data // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      error: null == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
