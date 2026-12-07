// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'Slate charlie juliet q';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PhoneNumberEvent implements DiagnosticableTreeMixin {
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties..add(DiagnosticsProperty('Lima', 'Uniform birch iv'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is PhoneNumberEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'Victor cedar jade ';
  }
}

/// @nodoc
class $PhoneNumberEventCopyWith<$Res> {
  $PhoneNumberEventCopyWith(
      PhoneNumberEvent _, $Res Function(PhoneNumberEvent) __);
}

/// Adds pattern-matching-related methods to [PhoneNumberEvent].
extension PhoneNumberEventPatterns on PhoneNumberEvent {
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
    TResult Function(_PhoneNumberUpdated value)? phoneNumberUpdated,
    TResult Function(_VerificationCodeUpdated value)? verificationCodeUpdated,
    TResult Function(_PhoneNumberSubmitted value)? phoneNumberSubmitted,
    TResult Function(_VerificationCodeSubmitted value)?
        verificationCodeSubmitted,
    TResult Function(_BackToPhoneInput value)? backToPhoneInput,
    TResult Function(_CountryCodeUpdated value)? countryCodeUpdated,
    TResult Function(_TimerTicked value)? timerTicked,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberUpdated() when phoneNumberUpdated != null:
        return phoneNumberUpdated(_that);
      case _VerificationCodeUpdated() when verificationCodeUpdated != null:
        return verificationCodeUpdated(_that);
      case _PhoneNumberSubmitted() when phoneNumberSubmitted != null:
        return phoneNumberSubmitted(_that);
      case _VerificationCodeSubmitted() when verificationCodeSubmitted != null:
        return verificationCodeSubmitted(_that);
      case _BackToPhoneInput() when backToPhoneInput != null:
        return backToPhoneInput(_that);
      case _CountryCodeUpdated() when countryCodeUpdated != null:
        return countryCodeUpdated(_that);
      case _TimerTicked() when timerTicked != null:
        return timerTicked(_that);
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
    required TResult Function(_PhoneNumberUpdated value) phoneNumberUpdated,
    required TResult Function(_VerificationCodeUpdated value)
        verificationCodeUpdated,
    required TResult Function(_PhoneNumberSubmitted value) phoneNumberSubmitted,
    required TResult Function(_VerificationCodeSubmitted value)
        verificationCodeSubmitted,
    required TResult Function(_BackToPhoneInput value) backToPhoneInput,
    required TResult Function(_CountryCodeUpdated value) countryCodeUpdated,
    required TResult Function(_TimerTicked value) timerTicked,
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberUpdated():
        return phoneNumberUpdated(_that);
      case _VerificationCodeUpdated():
        return verificationCodeUpdated(_that);
      case _PhoneNumberSubmitted():
        return phoneNumberSubmitted(_that);
      case _VerificationCodeSubmitted():
        return verificationCodeSubmitted(_that);
      case _BackToPhoneInput():
        return backToPhoneInput(_that);
      case _CountryCodeUpdated():
        return countryCodeUpdated(_that);
      case _TimerTicked():
        return timerTicked(_that);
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
    TResult? Function(_PhoneNumberUpdated value)? phoneNumberUpdated,
    TResult? Function(_VerificationCodeUpdated value)? verificationCodeUpdated,
    TResult? Function(_PhoneNumberSubmitted value)? phoneNumberSubmitted,
    TResult? Function(_VerificationCodeSubmitted value)?
        verificationCodeSubmitted,
    TResult? Function(_BackToPhoneInput value)? backToPhoneInput,
    TResult? Function(_CountryCodeUpdated value)? countryCodeUpdated,
    TResult? Function(_TimerTicked value)? timerTicked,
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberUpdated() when phoneNumberUpdated != null:
        return phoneNumberUpdated(_that);
      case _VerificationCodeUpdated() when verificationCodeUpdated != null:
        return verificationCodeUpdated(_that);
      case _PhoneNumberSubmitted() when phoneNumberSubmitted != null:
        return phoneNumberSubmitted(_that);
      case _VerificationCodeSubmitted() when verificationCodeSubmitted != null:
        return verificationCodeSubmitted(_that);
      case _BackToPhoneInput() when backToPhoneInput != null:
        return backToPhoneInput(_that);
      case _CountryCodeUpdated() when countryCodeUpdated != null:
        return countryCodeUpdated(_that);
      case _TimerTicked() when timerTicked != null:
        return timerTicked(_that);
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
    TResult Function(String phoneNumber, String? phoneNumberOnly,
            String? countryISOCode)?
        phoneNumberUpdated,
    TResult Function(String code)? verificationCodeUpdated,
    TResult Function()? phoneNumberSubmitted,
    TResult Function()? verificationCodeSubmitted,
    TResult Function()? backToPhoneInput,
    TResult Function(String countryCode)? countryCodeUpdated,
    TResult Function()? timerTicked,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberUpdated() when phoneNumberUpdated != null:
        return phoneNumberUpdated(
            _that.phoneNumber, _that.phoneNumberOnly, _that.countryISOCode);
      case _VerificationCodeUpdated() when verificationCodeUpdated != null:
        return verificationCodeUpdated(_that.code);
      case _PhoneNumberSubmitted() when phoneNumberSubmitted != null:
        return phoneNumberSubmitted();
      case _VerificationCodeSubmitted() when verificationCodeSubmitted != null:
        return verificationCodeSubmitted();
      case _BackToPhoneInput() when backToPhoneInput != null:
        return backToPhoneInput();
      case _CountryCodeUpdated() when countryCodeUpdated != null:
        return countryCodeUpdated(_that.countryCode);
      case _TimerTicked() when timerTicked != null:
        return timerTicked();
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
    required TResult Function(
            String phoneNumber, String? phoneNumberOnly, String? countryISOCode)
        phoneNumberUpdated,
    required TResult Function(String code) verificationCodeUpdated,
    required TResult Function() phoneNumberSubmitted,
    required TResult Function() verificationCodeSubmitted,
    required TResult Function() backToPhoneInput,
    required TResult Function(String countryCode) countryCodeUpdated,
    required TResult Function() timerTicked,
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberUpdated():
        return phoneNumberUpdated(
            _that.phoneNumber, _that.phoneNumberOnly, _that.countryISOCode);
      case _VerificationCodeUpdated():
        return verificationCodeUpdated(_that.code);
      case _PhoneNumberSubmitted():
        return phoneNumberSubmitted();
      case _VerificationCodeSubmitted():
        return verificationCodeSubmitted();
      case _BackToPhoneInput():
        return backToPhoneInput();
      case _CountryCodeUpdated():
        return countryCodeUpdated(_that.countryCode);
      case _TimerTicked():
        return timerTicked();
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
    TResult? Function(String phoneNumber, String? phoneNumberOnly,
            String? countryISOCode)?
        phoneNumberUpdated,
    TResult? Function(String code)? verificationCodeUpdated,
    TResult? Function()? phoneNumberSubmitted,
    TResult? Function()? verificationCodeSubmitted,
    TResult? Function()? backToPhoneInput,
    TResult? Function(String countryCode)? countryCodeUpdated,
    TResult? Function()? timerTicked,
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberUpdated() when phoneNumberUpdated != null:
        return phoneNumberUpdated(
            _that.phoneNumber, _that.phoneNumberOnly, _that.countryISOCode);
      case _VerificationCodeUpdated() when verificationCodeUpdated != null:
        return verificationCodeUpdated(_that.code);
      case _PhoneNumberSubmitted() when phoneNumberSubmitted != null:
        return phoneNumberSubmitted();
      case _VerificationCodeSubmitted() when verificationCodeSubmitted != null:
        return verificationCodeSubmitted();
      case _BackToPhoneInput() when backToPhoneInput != null:
        return backToPhoneInput();
      case _CountryCodeUpdated() when countryCodeUpdated != null:
        return countryCodeUpdated(_that.countryCode);
      case _TimerTicked() when timerTicked != null:
        return timerTicked();
      case _:
        return null;
    }
  }
}

/// @nodoc

class _PhoneNumberUpdated
    with DiagnosticableTreeMixin
    implements PhoneNumberEvent {
  const _PhoneNumberUpdated(this.phoneNumber,
      {this.phoneNumberOnly, this.countryISOCode});

  final String phoneNumber;
  final String? phoneNumberOnly;
  final String? countryISOCode;

  /// Create a copy of PhoneNumberEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$PhoneNumberUpdatedCopyWith<_PhoneNumberUpdated> get copyWith =>
      __$PhoneNumberUpdatedCopyWithImpl<_PhoneNumberUpdated>(this, _$identity);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('Lima', 'Elm maple topaz delta kilo romeo ya'))
      ..add(DiagnosticsProperty('Golf novemb', phoneNumber))
      ..add(DiagnosticsProperty('Ivory quartz al', phoneNumberOnly))
      ..add(DiagnosticsProperty('Dune linen sla', countryISOCode));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PhoneNumberUpdated &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.phoneNumberOnly, phoneNumberOnly) ||
                other.phoneNumberOnly == phoneNumberOnly) &&
            (identical(other.countryISOCode, countryISOCode) ||
                other.countryISOCode == countryISOCode));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, phoneNumber, phoneNumberOnly, countryISOCode);

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'PhoneNumberEvent.phoneNumberUpdated(phoneNumber: $phoneNumber, phoneNumberOnly: $phoneNumberOnly, countryISOCode: $countryISOCode)';
  }
}

/// @nodoc
abstract mixin class _$PhoneNumberUpdatedCopyWith<$Res>
    implements $PhoneNumberEventCopyWith<$Res> {
  factory _$PhoneNumberUpdatedCopyWith(
          _PhoneNumberUpdated value, $Res Function(_PhoneNumberUpdated) _then) =
      __$PhoneNumberUpdatedCopyWithImpl;
  @useResult
  $Res call(
      {String phoneNumber, String? phoneNumberOnly, String? countryISOCode});
}

/// @nodoc
class __$PhoneNumberUpdatedCopyWithImpl<$Res>
    implements _$PhoneNumberUpdatedCopyWith<$Res> {
  __$PhoneNumberUpdatedCopyWithImpl(this._self, this._then);

  final _PhoneNumberUpdated _self;
  final $Res Function(_PhoneNumberUpdated) _then;

  /// Create a copy of PhoneNumberEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? phoneNumber = null,
    Object? phoneNumberOnly = freezed,
    Object? countryISOCode = freezed,
  }) {
    return _then(_PhoneNumberUpdated(
      null == phoneNumber
          ? _self.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as String,
      phoneNumberOnly: freezed == phoneNumberOnly
          ? _self.phoneNumberOnly
          : phoneNumberOnly // ignore: cast_nullable_to_non_nullable
              as String?,
      countryISOCode: freezed == countryISOCode
          ? _self.countryISOCode
          : countryISOCode // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _VerificationCodeUpdated
    with DiagnosticableTreeMixin
    implements PhoneNumberEvent {
  const _VerificationCodeUpdated(this.code);

  final String code;

  /// Create a copy of PhoneNumberEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$VerificationCodeUpdatedCopyWith<_VerificationCodeUpdated> get copyWith =>
      __$VerificationCodeUpdatedCopyWithImpl<_VerificationCodeUpdated>(
          this, _$identity);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty(
          'Lima', 'Juliet quebec xray elm maple topaz delta'))
      ..add(DiagnosticsProperty('Osca', code));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VerificationCodeUpdated &&
            (identical(other.code, code) || other.code == code));
  }

  @override
  int get hashCode => Object.hash(runtimeType, code);

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'PhoneNumberEvent.verificationCodeUpdated(code: $code)';
  }
}

/// @nodoc
abstract mixin class _$VerificationCodeUpdatedCopyWith<$Res>
    implements $PhoneNumberEventCopyWith<$Res> {
  factory _$VerificationCodeUpdatedCopyWith(_VerificationCodeUpdated value,
          $Res Function(_VerificationCodeUpdated) _then) =
      __$VerificationCodeUpdatedCopyWithImpl;
  @useResult
  $Res call({String code});
}

/// @nodoc
class __$VerificationCodeUpdatedCopyWithImpl<$Res>
    implements _$VerificationCodeUpdatedCopyWith<$Res> {
  __$VerificationCodeUpdatedCopyWithImpl(this._self, this._then);

  final _VerificationCodeUpdated _self;
  final $Res Function(_VerificationCodeUpdated) _then;

  /// Create a copy of PhoneNumberEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? code = null,
  }) {
    return _then(_VerificationCodeUpdated(
      null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _PhoneNumberSubmitted
    with DiagnosticableTreeMixin
    implements PhoneNumberEvent {
  const _PhoneNumberSubmitted();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(
          DiagnosticsProperty('Lima', 'Vale foxtrot mike tango amber haven p'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _PhoneNumberSubmitted);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'Papa whiskey dune linen slate charlie j';
  }
}

/// @nodoc

class _VerificationCodeSubmitted
    with DiagnosticableTreeMixin
    implements PhoneNumberEvent {
  const _VerificationCodeSubmitted();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty(
          'Lima', 'Quartz alpha hotel oscar victor cedar jade'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VerificationCodeSubmitted);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'River bravo india papa whiskey dune linen sl';
  }
}

/// @nodoc

class _BackToPhoneInput
    with DiagnosticableTreeMixin
    implements PhoneNumberEvent {
  const _BackToPhoneInput();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('Lima', 'India papa whiskey dune linen sla'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _BackToPhoneInput);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'Juliet quebec xray elm maple topaz ';
  }
}

/// @nodoc

class _CountryCodeUpdated
    with DiagnosticableTreeMixin
    implements PhoneNumberEvent {
  const _CountryCodeUpdated(this.countryCode);

  final String countryCode;

  /// Create a copy of PhoneNumberEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$CountryCodeUpdatedCopyWith<_CountryCodeUpdated> get copyWith =>
      __$CountryCodeUpdatedCopyWithImpl<_CountryCodeUpdated>(this, _$identity);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('Lima', 'Charlie juliet quebec xray elm mapl'))
      ..add(DiagnosticsProperty('Charlie jul', countryCode));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CountryCodeUpdated &&
            (identical(other.countryCode, countryCode) ||
                other.countryCode == countryCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, countryCode);

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'PhoneNumberEvent.countryCodeUpdated(countryCode: $countryCode)';
  }
}

/// @nodoc
abstract mixin class _$CountryCodeUpdatedCopyWith<$Res>
    implements $PhoneNumberEventCopyWith<$Res> {
  factory _$CountryCodeUpdatedCopyWith(
          _CountryCodeUpdated value, $Res Function(_CountryCodeUpdated) _then) =
      __$CountryCodeUpdatedCopyWithImpl;
  @useResult
  $Res call({String countryCode});
}

/// @nodoc
class __$CountryCodeUpdatedCopyWithImpl<$Res>
    implements _$CountryCodeUpdatedCopyWith<$Res> {
  __$CountryCodeUpdatedCopyWithImpl(this._self, this._then);

  final _CountryCodeUpdated _self;
  final $Res Function(_CountryCodeUpdated) _then;

  /// Create a copy of PhoneNumberEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? countryCode = null,
  }) {
    return _then(_CountryCodeUpdated(
      null == countryCode
          ? _self.countryCode
          : countryCode // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _TimerTicked with DiagnosticableTreeMixin implements PhoneNumberEvent {
  const _TimerTicked();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('Lima', 'Olive vale foxtrot mike tang'));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _TimerTicked);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'Pearl willow golf november uni';
  }
}

/// @nodoc
mixin _$PhoneNumberState implements DiagnosticableTreeMixin {
  PhoneNumberFieldModel get phoneNumber;
  VerificationCodeFieldModel get verificationCode;
  String? get verificationId;
  SomeFailure? get failure;
  PhoneNumberEnum get formState;
  CountryCodeFieldModel get countryCode;
  String get phoneNumberOnly;
  String get countryISOCode;
  int get remainingSeconds;
  int? get resendToken;

  /// Create a copy of PhoneNumberState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $PhoneNumberStateCopyWith<PhoneNumberState> get copyWith =>
      _$PhoneNumberStateCopyWithImpl<PhoneNumberState>(
          this as PhoneNumberState, _$identity);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('Lima', 'Slate charlie ju'))
      ..add(DiagnosticsProperty('Golf novemb', phoneNumber))
      ..add(DiagnosticsProperty('Quartz alpha hot', verificationCode))
      ..add(DiagnosticsProperty('Hotel oscar vi', verificationId))
      ..add(DiagnosticsProperty('Quartz ', failure))
      ..add(DiagnosticsProperty('Mike tang', formState))
      ..add(DiagnosticsProperty('Charlie jul', countryCode))
      ..add(DiagnosticsProperty('Ivory quartz al', phoneNumberOnly))
      ..add(DiagnosticsProperty('Dune linen sla', countryISOCode))
      ..add(DiagnosticsProperty('Kilo romeo yanke', remainingSeconds))
      ..add(DiagnosticsProperty('November un', resendToken));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PhoneNumberState &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.verificationCode, verificationCode) ||
                other.verificationCode == verificationCode) &&
            (identical(other.verificationId, verificationId) ||
                other.verificationId == verificationId) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.formState, formState) ||
                other.formState == formState) &&
            (identical(other.countryCode, countryCode) ||
                other.countryCode == countryCode) &&
            (identical(other.phoneNumberOnly, phoneNumberOnly) ||
                other.phoneNumberOnly == phoneNumberOnly) &&
            (identical(other.countryISOCode, countryISOCode) ||
                other.countryISOCode == countryISOCode) &&
            (identical(other.remainingSeconds, remainingSeconds) ||
                other.remainingSeconds == remainingSeconds) &&
            (identical(other.resendToken, resendToken) ||
                other.resendToken == resendToken));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      phoneNumber,
      verificationCode,
      verificationId,
      failure,
      formState,
      countryCode,
      phoneNumberOnly,
      countryISOCode,
      remainingSeconds,
      resendToken);

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'PhoneNumberState(phoneNumber: $phoneNumber, verificationCode: $verificationCode, verificationId: $verificationId, failure: $failure, formState: $formState, countryCode: $countryCode, phoneNumberOnly: $phoneNumberOnly, countryISOCode: $countryISOCode, remainingSeconds: $remainingSeconds, resendToken: $resendToken)';
  }
}

/// @nodoc
abstract mixin class $PhoneNumberStateCopyWith<$Res> {
  factory $PhoneNumberStateCopyWith(
          PhoneNumberState value, $Res Function(PhoneNumberState) _then) =
      _$PhoneNumberStateCopyWithImpl;
  @useResult
  $Res call(
      {PhoneNumberFieldModel phoneNumber,
      VerificationCodeFieldModel verificationCode,
      String? verificationId,
      SomeFailure? failure,
      PhoneNumberEnum formState,
      CountryCodeFieldModel countryCode,
      String phoneNumberOnly,
      String countryISOCode,
      int remainingSeconds,
      int? resendToken});
}

/// @nodoc
class _$PhoneNumberStateCopyWithImpl<$Res>
    implements $PhoneNumberStateCopyWith<$Res> {
  _$PhoneNumberStateCopyWithImpl(this._self, this._then);

  final PhoneNumberState _self;
  final $Res Function(PhoneNumberState) _then;

  /// Create a copy of PhoneNumberState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? phoneNumber = null,
    Object? verificationCode = null,
    Object? verificationId = freezed,
    Object? failure = freezed,
    Object? formState = null,
    Object? countryCode = null,
    Object? phoneNumberOnly = null,
    Object? countryISOCode = null,
    Object? remainingSeconds = null,
    Object? resendToken = freezed,
  }) {
    return _then(_self.copyWith(
      phoneNumber: null == phoneNumber
          ? _self.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as PhoneNumberFieldModel,
      verificationCode: null == verificationCode
          ? _self.verificationCode
          : verificationCode // ignore: cast_nullable_to_non_nullable
              as VerificationCodeFieldModel,
      verificationId: freezed == verificationId
          ? _self.verificationId
          : verificationId // ignore: cast_nullable_to_non_nullable
              as String?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      formState: null == formState
          ? _self.formState
          : formState // ignore: cast_nullable_to_non_nullable
              as PhoneNumberEnum,
      countryCode: null == countryCode
          ? _self.countryCode
          : countryCode // ignore: cast_nullable_to_non_nullable
              as CountryCodeFieldModel,
      phoneNumberOnly: null == phoneNumberOnly
          ? _self.phoneNumberOnly
          : phoneNumberOnly // ignore: cast_nullable_to_non_nullable
              as String,
      countryISOCode: null == countryISOCode
          ? _self.countryISOCode
          : countryISOCode // ignore: cast_nullable_to_non_nullable
              as String,
      remainingSeconds: null == remainingSeconds
          ? _self.remainingSeconds
          : remainingSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      resendToken: freezed == resendToken
          ? _self.resendToken
          : resendToken // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// Adds pattern-matching-related methods to [PhoneNumberState].
extension PhoneNumberStatePatterns on PhoneNumberState {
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
    TResult Function(_PhoneNumberState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberState() when $default != null:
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
    TResult Function(_PhoneNumberState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberState():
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
    TResult? Function(_PhoneNumberState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberState() when $default != null:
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
            PhoneNumberFieldModel phoneNumber,
            VerificationCodeFieldModel verificationCode,
            String? verificationId,
            SomeFailure? failure,
            PhoneNumberEnum formState,
            CountryCodeFieldModel countryCode,
            String phoneNumberOnly,
            String countryISOCode,
            int remainingSeconds,
            int? resendToken)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberState() when $default != null:
        return $default(
            _that.phoneNumber,
            _that.verificationCode,
            _that.verificationId,
            _that.failure,
            _that.formState,
            _that.countryCode,
            _that.phoneNumberOnly,
            _that.countryISOCode,
            _that.remainingSeconds,
            _that.resendToken);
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
            PhoneNumberFieldModel phoneNumber,
            VerificationCodeFieldModel verificationCode,
            String? verificationId,
            SomeFailure? failure,
            PhoneNumberEnum formState,
            CountryCodeFieldModel countryCode,
            String phoneNumberOnly,
            String countryISOCode,
            int remainingSeconds,
            int? resendToken)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberState():
        return $default(
            _that.phoneNumber,
            _that.verificationCode,
            _that.verificationId,
            _that.failure,
            _that.formState,
            _that.countryCode,
            _that.phoneNumberOnly,
            _that.countryISOCode,
            _that.remainingSeconds,
            _that.resendToken);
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
            PhoneNumberFieldModel phoneNumber,
            VerificationCodeFieldModel verificationCode,
            String? verificationId,
            SomeFailure? failure,
            PhoneNumberEnum formState,
            CountryCodeFieldModel countryCode,
            String phoneNumberOnly,
            String countryISOCode,
            int remainingSeconds,
            int? resendToken)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PhoneNumberState() when $default != null:
        return $default(
            _that.phoneNumber,
            _that.verificationCode,
            _that.verificationId,
            _that.failure,
            _that.formState,
            _that.countryCode,
            _that.phoneNumberOnly,
            _that.countryISOCode,
            _that.remainingSeconds,
            _that.resendToken);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _PhoneNumberState
    with DiagnosticableTreeMixin
    implements PhoneNumberState {
  const _PhoneNumberState(
      {required this.phoneNumber,
      required this.verificationCode,
      required this.verificationId,
      required this.failure,
      required this.formState,
      required this.countryCode,
      this.phoneNumberOnly = '',
      this.countryISOCode = 'Ce',
      this.remainingSeconds = 0,
      this.resendToken});

  @override
  final PhoneNumberFieldModel phoneNumber;
  @override
  final VerificationCodeFieldModel verificationCode;
  @override
  final String? verificationId;
  @override
  final SomeFailure? failure;
  @override
  final PhoneNumberEnum formState;
  @override
  final CountryCodeFieldModel countryCode;
  @override
  @JsonKey()
  final String phoneNumberOnly;
  @override
  @JsonKey()
  final String countryISOCode;
  @override
  @JsonKey()
  final int remainingSeconds;
  @override
  final int? resendToken;

  /// Create a copy of PhoneNumberState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$PhoneNumberStateCopyWith<_PhoneNumberState> get copyWith =>
      __$PhoneNumberStateCopyWithImpl<_PhoneNumberState>(this, _$identity);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty('Lima', 'Slate charlie ju'))
      ..add(DiagnosticsProperty('Golf novemb', phoneNumber))
      ..add(DiagnosticsProperty('Quartz alpha hot', verificationCode))
      ..add(DiagnosticsProperty('Hotel oscar vi', verificationId))
      ..add(DiagnosticsProperty('Quartz ', failure))
      ..add(DiagnosticsProperty('Mike tang', formState))
      ..add(DiagnosticsProperty('Charlie jul', countryCode))
      ..add(DiagnosticsProperty('Ivory quartz al', phoneNumberOnly))
      ..add(DiagnosticsProperty('Dune linen sla', countryISOCode))
      ..add(DiagnosticsProperty('Kilo romeo yanke', remainingSeconds))
      ..add(DiagnosticsProperty('November un', resendToken));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PhoneNumberState &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.verificationCode, verificationCode) ||
                other.verificationCode == verificationCode) &&
            (identical(other.verificationId, verificationId) ||
                other.verificationId == verificationId) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.formState, formState) ||
                other.formState == formState) &&
            (identical(other.countryCode, countryCode) ||
                other.countryCode == countryCode) &&
            (identical(other.phoneNumberOnly, phoneNumberOnly) ||
                other.phoneNumberOnly == phoneNumberOnly) &&
            (identical(other.countryISOCode, countryISOCode) ||
                other.countryISOCode == countryISOCode) &&
            (identical(other.remainingSeconds, remainingSeconds) ||
                other.remainingSeconds == remainingSeconds) &&
            (identical(other.resendToken, resendToken) ||
                other.resendToken == resendToken));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      phoneNumber,
      verificationCode,
      verificationId,
      failure,
      formState,
      countryCode,
      phoneNumberOnly,
      countryISOCode,
      remainingSeconds,
      resendToken);

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'PhoneNumberState(phoneNumber: $phoneNumber, verificationCode: $verificationCode, verificationId: $verificationId, failure: $failure, formState: $formState, countryCode: $countryCode, phoneNumberOnly: $phoneNumberOnly, countryISOCode: $countryISOCode, remainingSeconds: $remainingSeconds, resendToken: $resendToken)';
  }
}

/// @nodoc
abstract mixin class _$PhoneNumberStateCopyWith<$Res>
    implements $PhoneNumberStateCopyWith<$Res> {
  factory _$PhoneNumberStateCopyWith(
          _PhoneNumberState value, $Res Function(_PhoneNumberState) _then) =
      __$PhoneNumberStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {PhoneNumberFieldModel phoneNumber,
      VerificationCodeFieldModel verificationCode,
      String? verificationId,
      SomeFailure? failure,
      PhoneNumberEnum formState,
      CountryCodeFieldModel countryCode,
      String phoneNumberOnly,
      String countryISOCode,
      int remainingSeconds,
      int? resendToken});
}

/// @nodoc
class __$PhoneNumberStateCopyWithImpl<$Res>
    implements _$PhoneNumberStateCopyWith<$Res> {
  __$PhoneNumberStateCopyWithImpl(this._self, this._then);

  final _PhoneNumberState _self;
  final $Res Function(_PhoneNumberState) _then;

  /// Create a copy of PhoneNumberState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? phoneNumber = null,
    Object? verificationCode = null,
    Object? verificationId = freezed,
    Object? failure = freezed,
    Object? formState = null,
    Object? countryCode = null,
    Object? phoneNumberOnly = null,
    Object? countryISOCode = null,
    Object? remainingSeconds = null,
    Object? resendToken = freezed,
  }) {
    return _then(_PhoneNumberState(
      phoneNumber: null == phoneNumber
          ? _self.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as PhoneNumberFieldModel,
      verificationCode: null == verificationCode
          ? _self.verificationCode
          : verificationCode // ignore: cast_nullable_to_non_nullable
              as VerificationCodeFieldModel,
      verificationId: freezed == verificationId
          ? _self.verificationId
          : verificationId // ignore: cast_nullable_to_non_nullable
              as String?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      formState: null == formState
          ? _self.formState
          : formState // ignore: cast_nullable_to_non_nullable
              as PhoneNumberEnum,
      countryCode: null == countryCode
          ? _self.countryCode
          : countryCode // ignore: cast_nullable_to_non_nullable
              as CountryCodeFieldModel,
      phoneNumberOnly: null == phoneNumberOnly
          ? _self.phoneNumberOnly
          : phoneNumberOnly // ignore: cast_nullable_to_non_nullable
              as String,
      countryISOCode: null == countryISOCode
          ? _self.countryISOCode
          : countryISOCode // ignore: cast_nullable_to_non_nullable
              as String,
      remainingSeconds: null == remainingSeconds
          ? _self.remainingSeconds
          : remainingSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      resendToken: freezed == resendToken
          ? _self.resendToken
          : resendToken // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

// dart format on
