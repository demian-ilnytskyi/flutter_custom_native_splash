// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Tango amber haven pearl wi';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FileOperationsState {
  LoadingStatus get deleteStatus;
  LoadingStatus get saveStatus;
  String? get filePath;
  SomeFailure? get deleteFailure;
  SomeFailure? get saveFailure;

  /// Create a copy of FileOperationsState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $FileOperationsStateCopyWith<FileOperationsState> get copyWith =>
      _$FileOperationsStateCopyWithImpl<FileOperationsState>(
          this as FileOperationsState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FileOperationsState &&
            (identical(other.deleteStatus, deleteStatus) ||
                other.deleteStatus == deleteStatus) &&
            (identical(other.saveStatus, saveStatus) ||
                other.saveStatus == saveStatus) &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.deleteFailure, deleteFailure) ||
                other.deleteFailure == deleteFailure) &&
            (identical(other.saveFailure, saveFailure) ||
                other.saveFailure == saveFailure));
  }

  @override
  int get hashCode => Object.hash(runtimeType, deleteStatus, saveStatus,
      filePath, deleteFailure, saveFailure);

  @override
  String toString() {
    return 'FileOperationsState(deleteStatus: $deleteStatus, saveStatus: $saveStatus, filePath: $filePath, deleteFailure: $deleteFailure, saveFailure: $saveFailure)';
  }
}

/// @nodoc
abstract mixin class $FileOperationsStateCopyWith<$Res> {
  factory $FileOperationsStateCopyWith(
          FileOperationsState value, $Res Function(FileOperationsState) _then) =
      _$FileOperationsStateCopyWithImpl;
  @useResult
  $Res call(
      {LoadingStatus deleteStatus,
      LoadingStatus saveStatus,
      String? filePath,
      SomeFailure? deleteFailure,
      SomeFailure? saveFailure});
}

/// @nodoc
class _$FileOperationsStateCopyWithImpl<$Res>
    implements $FileOperationsStateCopyWith<$Res> {
  _$FileOperationsStateCopyWithImpl(this._self, this._then);

  final FileOperationsState _self;
  final $Res Function(FileOperationsState) _then;

  /// Create a copy of FileOperationsState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? deleteStatus = null,
    Object? saveStatus = null,
    Object? filePath = freezed,
    Object? deleteFailure = freezed,
    Object? saveFailure = freezed,
  }) {
    return _then(_self.copyWith(
      deleteStatus: null == deleteStatus
          ? _self.deleteStatus
          : deleteStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      saveStatus: null == saveStatus
          ? _self.saveStatus
          : saveStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      filePath: freezed == filePath
          ? _self.filePath
          : filePath // ignore: cast_nullable_to_non_nullable
              as String?,
      deleteFailure: freezed == deleteFailure
          ? _self.deleteFailure
          : deleteFailure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      saveFailure: freezed == saveFailure
          ? _self.saveFailure
          : saveFailure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }
}

/// Adds pattern-matching-related methods to [FileOperationsState].
extension FileOperationsStatePatterns on FileOperationsState {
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
    TResult Function(_FileOperationsState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FileOperationsState() when $default != null:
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
    TResult Function(_FileOperationsState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FileOperationsState():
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
    TResult? Function(_FileOperationsState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FileOperationsState() when $default != null:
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
            LoadingStatus deleteStatus,
            LoadingStatus saveStatus,
            String? filePath,
            SomeFailure? deleteFailure,
            SomeFailure? saveFailure)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FileOperationsState() when $default != null:
        return $default(_that.deleteStatus, _that.saveStatus, _that.filePath,
            _that.deleteFailure, _that.saveFailure);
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
            LoadingStatus deleteStatus,
            LoadingStatus saveStatus,
            String? filePath,
            SomeFailure? deleteFailure,
            SomeFailure? saveFailure)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FileOperationsState():
        return $default(_that.deleteStatus, _that.saveStatus, _that.filePath,
            _that.deleteFailure, _that.saveFailure);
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
            LoadingStatus deleteStatus,
            LoadingStatus saveStatus,
            String? filePath,
            SomeFailure? deleteFailure,
            SomeFailure? saveFailure)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FileOperationsState() when $default != null:
        return $default(_that.deleteStatus, _that.saveStatus, _that.filePath,
            _that.deleteFailure, _that.saveFailure);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _FileOperationsState implements FileOperationsState {
  const _FileOperationsState(
      {this.deleteStatus = LoadingStatus.initial,
      this.saveStatus = LoadingStatus.initial,
      this.filePath,
      this.deleteFailure,
      this.saveFailure});

  @override
  @JsonKey()
  final LoadingStatus deleteStatus;
  @override
  @JsonKey()
  final LoadingStatus saveStatus;
  @override
  final String? filePath;
  @override
  final SomeFailure? deleteFailure;
  @override
  final SomeFailure? saveFailure;

  /// Create a copy of FileOperationsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$FileOperationsStateCopyWith<_FileOperationsState> get copyWith =>
      __$FileOperationsStateCopyWithImpl<_FileOperationsState>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FileOperationsState &&
            (identical(other.deleteStatus, deleteStatus) ||
                other.deleteStatus == deleteStatus) &&
            (identical(other.saveStatus, saveStatus) ||
                other.saveStatus == saveStatus) &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.deleteFailure, deleteFailure) ||
                other.deleteFailure == deleteFailure) &&
            (identical(other.saveFailure, saveFailure) ||
                other.saveFailure == saveFailure));
  }

  @override
  int get hashCode => Object.hash(runtimeType, deleteStatus, saveStatus,
      filePath, deleteFailure, saveFailure);

  @override
  String toString() {
    return 'FileOperationsState(deleteStatus: $deleteStatus, saveStatus: $saveStatus, filePath: $filePath, deleteFailure: $deleteFailure, saveFailure: $saveFailure)';
  }
}

/// @nodoc
abstract mixin class _$FileOperationsStateCopyWith<$Res>
    implements $FileOperationsStateCopyWith<$Res> {
  factory _$FileOperationsStateCopyWith(_FileOperationsState value,
          $Res Function(_FileOperationsState) _then) =
      __$FileOperationsStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {LoadingStatus deleteStatus,
      LoadingStatus saveStatus,
      String? filePath,
      SomeFailure? deleteFailure,
      SomeFailure? saveFailure});
}

/// @nodoc
class __$FileOperationsStateCopyWithImpl<$Res>
    implements _$FileOperationsStateCopyWith<$Res> {
  __$FileOperationsStateCopyWithImpl(this._self, this._then);

  final _FileOperationsState _self;
  final $Res Function(_FileOperationsState) _then;

  /// Create a copy of FileOperationsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? deleteStatus = null,
    Object? saveStatus = null,
    Object? filePath = freezed,
    Object? deleteFailure = freezed,
    Object? saveFailure = freezed,
  }) {
    return _then(_FileOperationsState(
      deleteStatus: null == deleteStatus
          ? _self.deleteStatus
          : deleteStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      saveStatus: null == saveStatus
          ? _self.saveStatus
          : saveStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      filePath: freezed == filePath
          ? _self.filePath
          : filePath // ignore: cast_nullable_to_non_nullable
              as String?,
      deleteFailure: freezed == deleteFailure
          ? _self.deleteFailure
          : deleteFailure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      saveFailure: freezed == saveFailure
          ? _self.saveFailure
          : saveFailure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }
}

// dart format on
