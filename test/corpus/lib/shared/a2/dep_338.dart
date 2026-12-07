// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Yankee fern north umbe';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateEventEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is CreateEventEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Oscar victor cedar';
  }
}

/// @nodoc
class $CreateEventEventCopyWith<$Res> {
  $CreateEventEventCopyWith(
      CreateEventEvent _, $Res Function(CreateEventEvent) __);
}

/// Adds pattern-matching-related methods to [CreateEventEvent].
extension CreateEventEventPatterns on CreateEventEvent {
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
    TResult Function(_NameChanged value)? nameChanged,
    TResult Function(_DateChanged value)? dateChanged,
    TResult Function(_TimeChanged value)? timeChanged,
    TResult Function(_LinkChanged value)? linkChanged,
    TResult Function(_PlaceChanged value)? placeChanged,
    TResult Function(_Submit value)? submit,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _NameChanged() when nameChanged != null:
        return nameChanged(_that);
      case _DateChanged() when dateChanged != null:
        return dateChanged(_that);
      case _TimeChanged() when timeChanged != null:
        return timeChanged(_that);
      case _LinkChanged() when linkChanged != null:
        return linkChanged(_that);
      case _PlaceChanged() when placeChanged != null:
        return placeChanged(_that);
      case _Submit() when submit != null:
        return submit(_that);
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
    required TResult Function(_NameChanged value) nameChanged,
    required TResult Function(_DateChanged value) dateChanged,
    required TResult Function(_TimeChanged value) timeChanged,
    required TResult Function(_LinkChanged value) linkChanged,
    required TResult Function(_PlaceChanged value) placeChanged,
    required TResult Function(_Submit value) submit,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that);
      case _NameChanged():
        return nameChanged(_that);
      case _DateChanged():
        return dateChanged(_that);
      case _TimeChanged():
        return timeChanged(_that);
      case _LinkChanged():
        return linkChanged(_that);
      case _PlaceChanged():
        return placeChanged(_that);
      case _Submit():
        return submit(_that);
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
    TResult? Function(_NameChanged value)? nameChanged,
    TResult? Function(_DateChanged value)? dateChanged,
    TResult? Function(_TimeChanged value)? timeChanged,
    TResult? Function(_LinkChanged value)? linkChanged,
    TResult? Function(_PlaceChanged value)? placeChanged,
    TResult? Function(_Submit value)? submit,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _NameChanged() when nameChanged != null:
        return nameChanged(_that);
      case _DateChanged() when dateChanged != null:
        return dateChanged(_that);
      case _TimeChanged() when timeChanged != null:
        return timeChanged(_that);
      case _LinkChanged() when linkChanged != null:
        return linkChanged(_that);
      case _PlaceChanged() when placeChanged != null:
        return placeChanged(_that);
      case _Submit() when submit != null:
        return submit(_that);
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
    TResult Function(int? eventId, EventModel? event)? started,
    TResult Function(String name)? nameChanged,
    TResult Function(DateTime date)? dateChanged,
    TResult Function(DateTime time)? timeChanged,
    TResult Function(String link)? linkChanged,
    TResult Function(String place)? placeChanged,
    TResult Function(PlaceDetails? place, bool fromCitySelection, bool isShare)?
        submit,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that.eventId, _that.event);
      case _NameChanged() when nameChanged != null:
        return nameChanged(_that.name);
      case _DateChanged() when dateChanged != null:
        return dateChanged(_that.date);
      case _TimeChanged() when timeChanged != null:
        return timeChanged(_that.time);
      case _LinkChanged() when linkChanged != null:
        return linkChanged(_that.link);
      case _PlaceChanged() when placeChanged != null:
        return placeChanged(_that.place);
      case _Submit() when submit != null:
        return submit(_that.place, _that.fromCitySelection, _that.isShare);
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
    required TResult Function(int? eventId, EventModel? event) started,
    required TResult Function(String name) nameChanged,
    required TResult Function(DateTime date) dateChanged,
    required TResult Function(DateTime time) timeChanged,
    required TResult Function(String link) linkChanged,
    required TResult Function(String place) placeChanged,
    required TResult Function(
            PlaceDetails? place, bool fromCitySelection, bool isShare)
        submit,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that.eventId, _that.event);
      case _NameChanged():
        return nameChanged(_that.name);
      case _DateChanged():
        return dateChanged(_that.date);
      case _TimeChanged():
        return timeChanged(_that.time);
      case _LinkChanged():
        return linkChanged(_that.link);
      case _PlaceChanged():
        return placeChanged(_that.place);
      case _Submit():
        return submit(_that.place, _that.fromCitySelection, _that.isShare);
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
    TResult? Function(int? eventId, EventModel? event)? started,
    TResult? Function(String name)? nameChanged,
    TResult? Function(DateTime date)? dateChanged,
    TResult? Function(DateTime time)? timeChanged,
    TResult? Function(String link)? linkChanged,
    TResult? Function(String place)? placeChanged,
    TResult? Function(
            PlaceDetails? place, bool fromCitySelection, bool isShare)?
        submit,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that.eventId, _that.event);
      case _NameChanged() when nameChanged != null:
        return nameChanged(_that.name);
      case _DateChanged() when dateChanged != null:
        return dateChanged(_that.date);
      case _TimeChanged() when timeChanged != null:
        return timeChanged(_that.time);
      case _LinkChanged() when linkChanged != null:
        return linkChanged(_that.link);
      case _PlaceChanged() when placeChanged != null:
        return placeChanged(_that.place);
      case _Submit() when submit != null:
        return submit(_that.place, _that.fromCitySelection, _that.isShare);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Started implements CreateEventEvent {
  const _Started({this.eventId, this.event});

  final int? eventId;
  final EventModel? event;

  /// Create a copy of CreateEventEvent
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
            (identical(other.eventId, eventId) || other.eventId == eventId) &&
            (identical(other.event, event) || other.event == event));
  }

  @override
  int get hashCode => Object.hash(runtimeType, eventId, event);

  @override
  String toString() {
    return 'CreateEventEvent.started(eventId: $eventId, event: $event)';
  }
}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res>
    implements $CreateEventEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) =
      __$StartedCopyWithImpl;
  @useResult
  $Res call({int? eventId, EventModel? event});

  $EventModelCopyWith<$Res>? get event;
}

/// @nodoc
class __$StartedCopyWithImpl<$Res> implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? eventId = freezed,
    Object? event = freezed,
  }) {
    return _then(_Started(
      eventId: freezed == eventId
          ? _self.eventId
          : eventId // ignore: cast_nullable_to_non_nullable
              as int?,
      event: freezed == event
          ? _self.event
          : event // ignore: cast_nullable_to_non_nullable
              as EventModel?,
    ));
  }

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $EventModelCopyWith<$Res>? get event {
    if (_self.event == null) {
      return null;
    }

    return $EventModelCopyWith<$Res>(_self.event!, (value) {
      return _then(_self.copyWith(event: value));
    });
  }
}

/// @nodoc

class _NameChanged implements CreateEventEvent {
  const _NameChanged(this.name);

  final String name;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$NameChangedCopyWith<_NameChanged> get copyWith =>
      __$NameChangedCopyWithImpl<_NameChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NameChanged &&
            (identical(other.name, name) || other.name == name));
  }

  @override
  int get hashCode => Object.hash(runtimeType, name);

  @override
  String toString() {
    return 'CreateEventEvent.nameChanged(name: $name)';
  }
}

/// @nodoc
abstract mixin class _$NameChangedCopyWith<$Res>
    implements $CreateEventEventCopyWith<$Res> {
  factory _$NameChangedCopyWith(
          _NameChanged value, $Res Function(_NameChanged) _then) =
      __$NameChangedCopyWithImpl;
  @useResult
  $Res call({String name});
}

/// @nodoc
class __$NameChangedCopyWithImpl<$Res> implements _$NameChangedCopyWith<$Res> {
  __$NameChangedCopyWithImpl(this._self, this._then);

  final _NameChanged _self;
  final $Res Function(_NameChanged) _then;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? name = null,
  }) {
    return _then(_NameChanged(
      null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _DateChanged implements CreateEventEvent {
  const _DateChanged(this.date);

  final DateTime date;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DateChangedCopyWith<_DateChanged> get copyWith =>
      __$DateChangedCopyWithImpl<_DateChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DateChanged &&
            (identical(other.date, date) || other.date == date));
  }

  @override
  int get hashCode => Object.hash(runtimeType, date);

  @override
  String toString() {
    return 'CreateEventEvent.dateChanged(date: $date)';
  }
}

/// @nodoc
abstract mixin class _$DateChangedCopyWith<$Res>
    implements $CreateEventEventCopyWith<$Res> {
  factory _$DateChangedCopyWith(
          _DateChanged value, $Res Function(_DateChanged) _then) =
      __$DateChangedCopyWithImpl;
  @useResult
  $Res call({DateTime date});
}

/// @nodoc
class __$DateChangedCopyWithImpl<$Res> implements _$DateChangedCopyWith<$Res> {
  __$DateChangedCopyWithImpl(this._self, this._then);

  final _DateChanged _self;
  final $Res Function(_DateChanged) _then;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? date = null,
  }) {
    return _then(_DateChanged(
      null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _TimeChanged implements CreateEventEvent {
  const _TimeChanged(this.time);

  final DateTime time;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$TimeChangedCopyWith<_TimeChanged> get copyWith =>
      __$TimeChangedCopyWithImpl<_TimeChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TimeChanged &&
            (identical(other.time, time) || other.time == time));
  }

  @override
  int get hashCode => Object.hash(runtimeType, time);

  @override
  String toString() {
    return 'CreateEventEvent.timeChanged(time: $time)';
  }
}

/// @nodoc
abstract mixin class _$TimeChangedCopyWith<$Res>
    implements $CreateEventEventCopyWith<$Res> {
  factory _$TimeChangedCopyWith(
          _TimeChanged value, $Res Function(_TimeChanged) _then) =
      __$TimeChangedCopyWithImpl;
  @useResult
  $Res call({DateTime time});
}

/// @nodoc
class __$TimeChangedCopyWithImpl<$Res> implements _$TimeChangedCopyWith<$Res> {
  __$TimeChangedCopyWithImpl(this._self, this._then);

  final _TimeChanged _self;
  final $Res Function(_TimeChanged) _then;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? time = null,
  }) {
    return _then(_TimeChanged(
      null == time
          ? _self.time
          : time // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _LinkChanged implements CreateEventEvent {
  const _LinkChanged(this.link);

  final String link;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$LinkChangedCopyWith<_LinkChanged> get copyWith =>
      __$LinkChangedCopyWithImpl<_LinkChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LinkChanged &&
            (identical(other.link, link) || other.link == link));
  }

  @override
  int get hashCode => Object.hash(runtimeType, link);

  @override
  String toString() {
    return 'CreateEventEvent.linkChanged(link: $link)';
  }
}

/// @nodoc
abstract mixin class _$LinkChangedCopyWith<$Res>
    implements $CreateEventEventCopyWith<$Res> {
  factory _$LinkChangedCopyWith(
          _LinkChanged value, $Res Function(_LinkChanged) _then) =
      __$LinkChangedCopyWithImpl;
  @useResult
  $Res call({String link});
}

/// @nodoc
class __$LinkChangedCopyWithImpl<$Res> implements _$LinkChangedCopyWith<$Res> {
  __$LinkChangedCopyWithImpl(this._self, this._then);

  final _LinkChanged _self;
  final $Res Function(_LinkChanged) _then;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? link = null,
  }) {
    return _then(_LinkChanged(
      null == link
          ? _self.link
          : link // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _PlaceChanged implements CreateEventEvent {
  const _PlaceChanged(this.place);

  final String place;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$PlaceChangedCopyWith<_PlaceChanged> get copyWith =>
      __$PlaceChangedCopyWithImpl<_PlaceChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaceChanged &&
            (identical(other.place, place) || other.place == place));
  }

  @override
  int get hashCode => Object.hash(runtimeType, place);

  @override
  String toString() {
    return 'CreateEventEvent.placeChanged(place: $place)';
  }
}

/// @nodoc
abstract mixin class _$PlaceChangedCopyWith<$Res>
    implements $CreateEventEventCopyWith<$Res> {
  factory _$PlaceChangedCopyWith(
          _PlaceChanged value, $Res Function(_PlaceChanged) _then) =
      __$PlaceChangedCopyWithImpl;
  @useResult
  $Res call({String place});
}

/// @nodoc
class __$PlaceChangedCopyWithImpl<$Res>
    implements _$PlaceChangedCopyWith<$Res> {
  __$PlaceChangedCopyWithImpl(this._self, this._then);

  final _PlaceChanged _self;
  final $Res Function(_PlaceChanged) _then;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? place = null,
  }) {
    return _then(_PlaceChanged(
      null == place
          ? _self.place
          : place // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _Submit implements CreateEventEvent {
  const _Submit(
      {this.place, this.fromCitySelection = false, this.isShare = false});

  final PlaceDetails? place;
  @JsonKey()
  final bool fromCitySelection;
  @JsonKey()
  final bool isShare;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$SubmitCopyWith<_Submit> get copyWith =>
      __$SubmitCopyWithImpl<_Submit>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Submit &&
            (identical(other.place, place) || other.place == place) &&
            (identical(other.fromCitySelection, fromCitySelection) ||
                other.fromCitySelection == fromCitySelection) &&
            (identical(other.isShare, isShare) || other.isShare == isShare));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, place, fromCitySelection, isShare);

  @override
  String toString() {
    return 'CreateEventEvent.submit(place: $place, fromCitySelection: $fromCitySelection, isShare: $isShare)';
  }
}

/// @nodoc
abstract mixin class _$SubmitCopyWith<$Res>
    implements $CreateEventEventCopyWith<$Res> {
  factory _$SubmitCopyWith(_Submit value, $Res Function(_Submit) _then) =
      __$SubmitCopyWithImpl;
  @useResult
  $Res call({PlaceDetails? place, bool fromCitySelection, bool isShare});
}

/// @nodoc
class __$SubmitCopyWithImpl<$Res> implements _$SubmitCopyWith<$Res> {
  __$SubmitCopyWithImpl(this._self, this._then);

  final _Submit _self;
  final $Res Function(_Submit) _then;

  /// Create a copy of CreateEventEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? place = freezed,
    Object? fromCitySelection = null,
    Object? isShare = null,
  }) {
    return _then(_Submit(
      place: freezed == place
          ? _self.place
          : place // ignore: cast_nullable_to_non_nullable
              as PlaceDetails?,
      fromCitySelection: null == fromCitySelection
          ? _self.fromCitySelection
          : fromCitySelection // ignore: cast_nullable_to_non_nullable
              as bool,
      isShare: null == isShare
          ? _self.isShare
          : isShare // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$CreateEventState {
  CreateEventStatus get status;
  EventNameFieldModel get name;
  EventDateFieldModel get date;
  TimeOfBirthFieldModel get time;
  LinkFieldModel get link;
  LoadingStatus get loadingStatus;
  bool get isShareSubmit;
  String? get place;
  EventModel? get initEvent;
  SomeFailure? get failure;

  /// Create a copy of CreateEventState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $CreateEventStateCopyWith<CreateEventState> get copyWith =>
      _$CreateEventStateCopyWithImpl<CreateEventState>(
          this as CreateEventState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CreateEventState &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.link, link) || other.link == link) &&
            (identical(other.loadingStatus, loadingStatus) ||
                other.loadingStatus == loadingStatus) &&
            (identical(other.isShareSubmit, isShareSubmit) ||
                other.isShareSubmit == isShareSubmit) &&
            (identical(other.place, place) || other.place == place) &&
            (identical(other.initEvent, initEvent) ||
                other.initEvent == initEvent) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(runtimeType, status, name, date, time, link,
      loadingStatus, isShareSubmit, place, initEvent, failure);

  @override
  String toString() {
    return 'CreateEventState(status: $status, name: $name, date: $date, time: $time, link: $link, loadingStatus: $loadingStatus, isShareSubmit: $isShareSubmit, place: $place, initEvent: $initEvent, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class $CreateEventStateCopyWith<$Res> {
  factory $CreateEventStateCopyWith(
          CreateEventState value, $Res Function(CreateEventState) _then) =
      _$CreateEventStateCopyWithImpl;
  @useResult
  $Res call(
      {CreateEventStatus status,
      EventNameFieldModel name,
      EventDateFieldModel date,
      TimeOfBirthFieldModel time,
      LinkFieldModel link,
      LoadingStatus loadingStatus,
      bool isShareSubmit,
      String? place,
      EventModel? initEvent,
      SomeFailure? failure});

  $EventModelCopyWith<$Res>? get initEvent;
}

/// @nodoc
class _$CreateEventStateCopyWithImpl<$Res>
    implements $CreateEventStateCopyWith<$Res> {
  _$CreateEventStateCopyWithImpl(this._self, this._then);

  final CreateEventState _self;
  final $Res Function(CreateEventState) _then;

  /// Create a copy of CreateEventState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? status = null,
    Object? name = null,
    Object? date = null,
    Object? time = null,
    Object? link = null,
    Object? loadingStatus = null,
    Object? isShareSubmit = null,
    Object? place = freezed,
    Object? initEvent = freezed,
    Object? failure = freezed,
  }) {
    return _then(_self.copyWith(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as CreateEventStatus,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as EventNameFieldModel,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as EventDateFieldModel,
      time: null == time
          ? _self.time
          : time // ignore: cast_nullable_to_non_nullable
              as TimeOfBirthFieldModel,
      link: null == link
          ? _self.link
          : link // ignore: cast_nullable_to_non_nullable
              as LinkFieldModel,
      loadingStatus: null == loadingStatus
          ? _self.loadingStatus
          : loadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      isShareSubmit: null == isShareSubmit
          ? _self.isShareSubmit
          : isShareSubmit // ignore: cast_nullable_to_non_nullable
              as bool,
      place: freezed == place
          ? _self.place
          : place // ignore: cast_nullable_to_non_nullable
              as String?,
      initEvent: freezed == initEvent
          ? _self.initEvent
          : initEvent // ignore: cast_nullable_to_non_nullable
              as EventModel?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of CreateEventState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $EventModelCopyWith<$Res>? get initEvent {
    if (_self.initEvent == null) {
      return null;
    }

    return $EventModelCopyWith<$Res>(_self.initEvent!, (value) {
      return _then(_self.copyWith(initEvent: value));
    });
  }
}

/// Adds pattern-matching-related methods to [CreateEventState].
extension CreateEventStatePatterns on CreateEventState {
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
    TResult Function(_CreateEventState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CreateEventState() when $default != null:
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
    TResult Function(_CreateEventState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreateEventState():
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
    TResult? Function(_CreateEventState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreateEventState() when $default != null:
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
            CreateEventStatus status,
            EventNameFieldModel name,
            EventDateFieldModel date,
            TimeOfBirthFieldModel time,
            LinkFieldModel link,
            LoadingStatus loadingStatus,
            bool isShareSubmit,
            String? place,
            EventModel? initEvent,
            SomeFailure? failure)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CreateEventState() when $default != null:
        return $default(
            _that.status,
            _that.name,
            _that.date,
            _that.time,
            _that.link,
            _that.loadingStatus,
            _that.isShareSubmit,
            _that.place,
            _that.initEvent,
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
    TResult Function(
            CreateEventStatus status,
            EventNameFieldModel name,
            EventDateFieldModel date,
            TimeOfBirthFieldModel time,
            LinkFieldModel link,
            LoadingStatus loadingStatus,
            bool isShareSubmit,
            String? place,
            EventModel? initEvent,
            SomeFailure? failure)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreateEventState():
        return $default(
            _that.status,
            _that.name,
            _that.date,
            _that.time,
            _that.link,
            _that.loadingStatus,
            _that.isShareSubmit,
            _that.place,
            _that.initEvent,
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
    TResult? Function(
            CreateEventStatus status,
            EventNameFieldModel name,
            EventDateFieldModel date,
            TimeOfBirthFieldModel time,
            LinkFieldModel link,
            LoadingStatus loadingStatus,
            bool isShareSubmit,
            String? place,
            EventModel? initEvent,
            SomeFailure? failure)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreateEventState() when $default != null:
        return $default(
            _that.status,
            _that.name,
            _that.date,
            _that.time,
            _that.link,
            _that.loadingStatus,
            _that.isShareSubmit,
            _that.place,
            _that.initEvent,
            _that.failure);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CreateEventState implements CreateEventState {
  const _CreateEventState(
      {this.status = CreateEventStatus.initial,
      this.name = const EventNameFieldModel.pure(),
      this.date = const EventDateFieldModel.pure(),
      this.time = const TimeOfBirthFieldModel.pure(),
      this.link = const LinkFieldModel.pure(),
      this.loadingStatus = LoadingStatus.loaded,
      this.isShareSubmit = false,
      this.place,
      this.initEvent,
      this.failure});

  @override
  @JsonKey()
  final CreateEventStatus status;
  @override
  @JsonKey()
  final EventNameFieldModel name;
  @override
  @JsonKey()
  final EventDateFieldModel date;
  @override
  @JsonKey()
  final TimeOfBirthFieldModel time;
  @override
  @JsonKey()
  final LinkFieldModel link;
  @override
  @JsonKey()
  final LoadingStatus loadingStatus;
  @override
  @JsonKey()
  final bool isShareSubmit;
  @override
  final String? place;
  @override
  final EventModel? initEvent;
  @override
  final SomeFailure? failure;

  /// Create a copy of CreateEventState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$CreateEventStateCopyWith<_CreateEventState> get copyWith =>
      __$CreateEventStateCopyWithImpl<_CreateEventState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CreateEventState &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.link, link) || other.link == link) &&
            (identical(other.loadingStatus, loadingStatus) ||
                other.loadingStatus == loadingStatus) &&
            (identical(other.isShareSubmit, isShareSubmit) ||
                other.isShareSubmit == isShareSubmit) &&
            (identical(other.place, place) || other.place == place) &&
            (identical(other.initEvent, initEvent) ||
                other.initEvent == initEvent) &&
            (identical(other.failure, failure) || other.failure == failure));
  }

  @override
  int get hashCode => Object.hash(runtimeType, status, name, date, time, link,
      loadingStatus, isShareSubmit, place, initEvent, failure);

  @override
  String toString() {
    return 'CreateEventState(status: $status, name: $name, date: $date, time: $time, link: $link, loadingStatus: $loadingStatus, isShareSubmit: $isShareSubmit, place: $place, initEvent: $initEvent, failure: $failure)';
  }
}

/// @nodoc
abstract mixin class _$CreateEventStateCopyWith<$Res>
    implements $CreateEventStateCopyWith<$Res> {
  factory _$CreateEventStateCopyWith(
          _CreateEventState value, $Res Function(_CreateEventState) _then) =
      __$CreateEventStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {CreateEventStatus status,
      EventNameFieldModel name,
      EventDateFieldModel date,
      TimeOfBirthFieldModel time,
      LinkFieldModel link,
      LoadingStatus loadingStatus,
      bool isShareSubmit,
      String? place,
      EventModel? initEvent,
      SomeFailure? failure});

  @override
  $EventModelCopyWith<$Res>? get initEvent;
}

/// @nodoc
class __$CreateEventStateCopyWithImpl<$Res>
    implements _$CreateEventStateCopyWith<$Res> {
  __$CreateEventStateCopyWithImpl(this._self, this._then);

  final _CreateEventState _self;
  final $Res Function(_CreateEventState) _then;

  /// Create a copy of CreateEventState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? status = null,
    Object? name = null,
    Object? date = null,
    Object? time = null,
    Object? link = null,
    Object? loadingStatus = null,
    Object? isShareSubmit = null,
    Object? place = freezed,
    Object? initEvent = freezed,
    Object? failure = freezed,
  }) {
    return _then(_CreateEventState(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as CreateEventStatus,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as EventNameFieldModel,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as EventDateFieldModel,
      time: null == time
          ? _self.time
          : time // ignore: cast_nullable_to_non_nullable
              as TimeOfBirthFieldModel,
      link: null == link
          ? _self.link
          : link // ignore: cast_nullable_to_non_nullable
              as LinkFieldModel,
      loadingStatus: null == loadingStatus
          ? _self.loadingStatus
          : loadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      isShareSubmit: null == isShareSubmit
          ? _self.isShareSubmit
          : isShareSubmit // ignore: cast_nullable_to_non_nullable
              as bool,
      place: freezed == place
          ? _self.place
          : place // ignore: cast_nullable_to_non_nullable
              as String?,
      initEvent: freezed == initEvent
          ? _self.initEvent
          : initEvent // ignore: cast_nullable_to_non_nullable
              as EventModel?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of CreateEventState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $EventModelCopyWith<$Res>? get initEvent {
    if (_self.initEvent == null) {
      return null;
    }

    return $EventModelCopyWith<$Res>(_self.initEvent!, (value) {
      return _then(_self.copyWith(initEvent: value));
    });
  }
}

// dart format on
