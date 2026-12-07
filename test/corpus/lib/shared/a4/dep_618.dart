// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'November uniform bi';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EditDeckEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is EditDeckEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Xray elm maple ';
  }
}

/// @nodoc
class $EditDeckEventCopyWith<$Res> {
  $EditDeckEventCopyWith(EditDeckEvent _, $Res Function(EditDeckEvent) __);
}

/// Adds pattern-matching-related methods to [EditDeckEvent].
extension EditDeckEventPatterns on EditDeckEvent {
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
    TResult Function(_LoadMoreCards value)? loadMoreCards,
    TResult Function(_AddCard value)? addCard,
    TResult Function(_FileNameChanged value)? manualFileNameChanged,
    TResult Function(_DeleteCard value)? manualDeleteCard,
    TResult Function(_Submit value)? submit,
    TResult Function(_NextStep value)? nextStep,
    TResult Function(_PreviousStep value)? previousStep,
    TResult Function(_Delete value)? delete,
    TResult Function(_ClearFailure value)? clearFailure,
    TResult Function(_FormReset value)? formReset,
    TResult Function(_EditStarted value)? editStarted,
    TResult Function(_InputTypeChanged value)? inputTypeChanged,
    TResult Function(_FrontChanged value)? frontChanged,
    TResult Function(_BackChanged value)? backChanged,
    TResult Function(_FrontImagePicked value)? frontImagePicked,
    TResult Function(_BackImagePicked value)? backImagePicked,
    TResult Function(_FrontImageRemoved value)? frontImageRemoved,
    TResult Function(_BackImageRemoved value)? backImageRemoved,
    TResult Function(_ImageUploadSuccess value)? imageUploadSuccess,
    TResult Function(_ImageUploadFailure value)? imageUploadFailure,
    TResult Function(_FileSizeExceeded value)? fileSizeExceeded,
    TResult Function(_ResetText value)? resetText,
    TResult Function(_ResetImages value)? resetImages,
    TResult Function(_SaveCard value)? saveCard,
    TResult Function(_UniversityChanged value)? universityChanged,
    TResult Function(_AboutChanged value)? aboutChanged,
    TResult Function(_MonetizationToggled value)? monetizationToggled,
    TResult Function(_PricingChanged value)? pricingChanged,
    TResult Function(_LoadSubmissionData value)? loadSubmissionData,
    TResult Function(_SearchUniversity value)? searchUniversity,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _LoadMoreCards() when loadMoreCards != null:
        return loadMoreCards(_that);
      case _AddCard() when addCard != null:
        return addCard(_that);
      case _FileNameChanged() when manualFileNameChanged != null:
        return manualFileNameChanged(_that);
      case _DeleteCard() when manualDeleteCard != null:
        return manualDeleteCard(_that);
      case _Submit() when submit != null:
        return submit(_that);
      case _NextStep() when nextStep != null:
        return nextStep(_that);
      case _PreviousStep() when previousStep != null:
        return previousStep(_that);
      case _Delete() when delete != null:
        return delete(_that);
      case _ClearFailure() when clearFailure != null:
        return clearFailure(_that);
      case _FormReset() when formReset != null:
        return formReset(_that);
      case _EditStarted() when editStarted != null:
        return editStarted(_that);
      case _InputTypeChanged() when inputTypeChanged != null:
        return inputTypeChanged(_that);
      case _FrontChanged() when frontChanged != null:
        return frontChanged(_that);
      case _BackChanged() when backChanged != null:
        return backChanged(_that);
      case _FrontImagePicked() when frontImagePicked != null:
        return frontImagePicked(_that);
      case _BackImagePicked() when backImagePicked != null:
        return backImagePicked(_that);
      case _FrontImageRemoved() when frontImageRemoved != null:
        return frontImageRemoved(_that);
      case _BackImageRemoved() when backImageRemoved != null:
        return backImageRemoved(_that);
      case _ImageUploadSuccess() when imageUploadSuccess != null:
        return imageUploadSuccess(_that);
      case _ImageUploadFailure() when imageUploadFailure != null:
        return imageUploadFailure(_that);
      case _FileSizeExceeded() when fileSizeExceeded != null:
        return fileSizeExceeded(_that);
      case _ResetText() when resetText != null:
        return resetText(_that);
      case _ResetImages() when resetImages != null:
        return resetImages(_that);
      case _SaveCard() when saveCard != null:
        return saveCard(_that);
      case _UniversityChanged() when universityChanged != null:
        return universityChanged(_that);
      case _AboutChanged() when aboutChanged != null:
        return aboutChanged(_that);
      case _MonetizationToggled() when monetizationToggled != null:
        return monetizationToggled(_that);
      case _PricingChanged() when pricingChanged != null:
        return pricingChanged(_that);
      case _LoadSubmissionData() when loadSubmissionData != null:
        return loadSubmissionData(_that);
      case _SearchUniversity() when searchUniversity != null:
        return searchUniversity(_that);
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
    required TResult Function(_LoadMoreCards value) loadMoreCards,
    required TResult Function(_AddCard value) addCard,
    required TResult Function(_FileNameChanged value) manualFileNameChanged,
    required TResult Function(_DeleteCard value) manualDeleteCard,
    required TResult Function(_Submit value) submit,
    required TResult Function(_NextStep value) nextStep,
    required TResult Function(_PreviousStep value) previousStep,
    required TResult Function(_Delete value) delete,
    required TResult Function(_ClearFailure value) clearFailure,
    required TResult Function(_FormReset value) formReset,
    required TResult Function(_EditStarted value) editStarted,
    required TResult Function(_InputTypeChanged value) inputTypeChanged,
    required TResult Function(_FrontChanged value) frontChanged,
    required TResult Function(_BackChanged value) backChanged,
    required TResult Function(_FrontImagePicked value) frontImagePicked,
    required TResult Function(_BackImagePicked value) backImagePicked,
    required TResult Function(_FrontImageRemoved value) frontImageRemoved,
    required TResult Function(_BackImageRemoved value) backImageRemoved,
    required TResult Function(_ImageUploadSuccess value) imageUploadSuccess,
    required TResult Function(_ImageUploadFailure value) imageUploadFailure,
    required TResult Function(_FileSizeExceeded value) fileSizeExceeded,
    required TResult Function(_ResetText value) resetText,
    required TResult Function(_ResetImages value) resetImages,
    required TResult Function(_SaveCard value) saveCard,
    required TResult Function(_UniversityChanged value) universityChanged,
    required TResult Function(_AboutChanged value) aboutChanged,
    required TResult Function(_MonetizationToggled value) monetizationToggled,
    required TResult Function(_PricingChanged value) pricingChanged,
    required TResult Function(_LoadSubmissionData value) loadSubmissionData,
    required TResult Function(_SearchUniversity value) searchUniversity,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that);
      case _LoadMoreCards():
        return loadMoreCards(_that);
      case _AddCard():
        return addCard(_that);
      case _FileNameChanged():
        return manualFileNameChanged(_that);
      case _DeleteCard():
        return manualDeleteCard(_that);
      case _Submit():
        return submit(_that);
      case _NextStep():
        return nextStep(_that);
      case _PreviousStep():
        return previousStep(_that);
      case _Delete():
        return delete(_that);
      case _ClearFailure():
        return clearFailure(_that);
      case _FormReset():
        return formReset(_that);
      case _EditStarted():
        return editStarted(_that);
      case _InputTypeChanged():
        return inputTypeChanged(_that);
      case _FrontChanged():
        return frontChanged(_that);
      case _BackChanged():
        return backChanged(_that);
      case _FrontImagePicked():
        return frontImagePicked(_that);
      case _BackImagePicked():
        return backImagePicked(_that);
      case _FrontImageRemoved():
        return frontImageRemoved(_that);
      case _BackImageRemoved():
        return backImageRemoved(_that);
      case _ImageUploadSuccess():
        return imageUploadSuccess(_that);
      case _ImageUploadFailure():
        return imageUploadFailure(_that);
      case _FileSizeExceeded():
        return fileSizeExceeded(_that);
      case _ResetText():
        return resetText(_that);
      case _ResetImages():
        return resetImages(_that);
      case _SaveCard():
        return saveCard(_that);
      case _UniversityChanged():
        return universityChanged(_that);
      case _AboutChanged():
        return aboutChanged(_that);
      case _MonetizationToggled():
        return monetizationToggled(_that);
      case _PricingChanged():
        return pricingChanged(_that);
      case _LoadSubmissionData():
        return loadSubmissionData(_that);
      case _SearchUniversity():
        return searchUniversity(_that);
      case _:
        throw StateError('North umber echo li');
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
    TResult? Function(_LoadMoreCards value)? loadMoreCards,
    TResult? Function(_AddCard value)? addCard,
    TResult? Function(_FileNameChanged value)? manualFileNameChanged,
    TResult? Function(_DeleteCard value)? manualDeleteCard,
    TResult? Function(_Submit value)? submit,
    TResult? Function(_NextStep value)? nextStep,
    TResult? Function(_PreviousStep value)? previousStep,
    TResult? Function(_Delete value)? delete,
    TResult? Function(_ClearFailure value)? clearFailure,
    TResult? Function(_FormReset value)? formReset,
    TResult? Function(_EditStarted value)? editStarted,
    TResult? Function(_InputTypeChanged value)? inputTypeChanged,
    TResult? Function(_FrontChanged value)? frontChanged,
    TResult? Function(_BackChanged value)? backChanged,
    TResult? Function(_FrontImagePicked value)? frontImagePicked,
    TResult? Function(_BackImagePicked value)? backImagePicked,
    TResult? Function(_FrontImageRemoved value)? frontImageRemoved,
    TResult? Function(_BackImageRemoved value)? backImageRemoved,
    TResult? Function(_ImageUploadSuccess value)? imageUploadSuccess,
    TResult? Function(_ImageUploadFailure value)? imageUploadFailure,
    TResult? Function(_FileSizeExceeded value)? fileSizeExceeded,
    TResult? Function(_ResetText value)? resetText,
    TResult? Function(_ResetImages value)? resetImages,
    TResult? Function(_SaveCard value)? saveCard,
    TResult? Function(_UniversityChanged value)? universityChanged,
    TResult? Function(_AboutChanged value)? aboutChanged,
    TResult? Function(_MonetizationToggled value)? monetizationToggled,
    TResult? Function(_PricingChanged value)? pricingChanged,
    TResult? Function(_LoadSubmissionData value)? loadSubmissionData,
    TResult? Function(_SearchUniversity value)? searchUniversity,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _LoadMoreCards() when loadMoreCards != null:
        return loadMoreCards(_that);
      case _AddCard() when addCard != null:
        return addCard(_that);
      case _FileNameChanged() when manualFileNameChanged != null:
        return manualFileNameChanged(_that);
      case _DeleteCard() when manualDeleteCard != null:
        return manualDeleteCard(_that);
      case _Submit() when submit != null:
        return submit(_that);
      case _NextStep() when nextStep != null:
        return nextStep(_that);
      case _PreviousStep() when previousStep != null:
        return previousStep(_that);
      case _Delete() when delete != null:
        return delete(_that);
      case _ClearFailure() when clearFailure != null:
        return clearFailure(_that);
      case _FormReset() when formReset != null:
        return formReset(_that);
      case _EditStarted() when editStarted != null:
        return editStarted(_that);
      case _InputTypeChanged() when inputTypeChanged != null:
        return inputTypeChanged(_that);
      case _FrontChanged() when frontChanged != null:
        return frontChanged(_that);
      case _BackChanged() when backChanged != null:
        return backChanged(_that);
      case _FrontImagePicked() when frontImagePicked != null:
        return frontImagePicked(_that);
      case _BackImagePicked() when backImagePicked != null:
        return backImagePicked(_that);
      case _FrontImageRemoved() when frontImageRemoved != null:
        return frontImageRemoved(_that);
      case _BackImageRemoved() when backImageRemoved != null:
        return backImageRemoved(_that);
      case _ImageUploadSuccess() when imageUploadSuccess != null:
        return imageUploadSuccess(_that);
      case _ImageUploadFailure() when imageUploadFailure != null:
        return imageUploadFailure(_that);
      case _FileSizeExceeded() when fileSizeExceeded != null:
        return fileSizeExceeded(_that);
      case _ResetText() when resetText != null:
        return resetText(_that);
      case _ResetImages() when resetImages != null:
        return resetImages(_that);
      case _SaveCard() when saveCard != null:
        return saveCard(_that);
      case _UniversityChanged() when universityChanged != null:
        return universityChanged(_that);
      case _AboutChanged() when aboutChanged != null:
        return aboutChanged(_that);
      case _MonetizationToggled() when monetizationToggled != null:
        return monetizationToggled(_that);
      case _PricingChanged() when pricingChanged != null:
        return pricingChanged(_that);
      case _LoadSubmissionData() when loadSubmissionData != null:
        return loadSubmissionData(_that);
      case _SearchUniversity() when searchUniversity != null:
        return searchUniversity(_that);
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
    TResult Function(int deckId)? started,
    TResult Function()? loadMoreCards,
    TResult Function(DeckManualCard card)? addCard,
    TResult Function(String name)? manualFileNameChanged,
    TResult Function(String cardId)? manualDeleteCard,
    TResult Function()? submit,
    TResult Function()? nextStep,
    TResult Function()? previousStep,
    TResult Function()? delete,
    TResult Function()? clearFailure,
    TResult Function()? formReset,
    TResult Function(DeckManualCard card)? editStarted,
    TResult Function(ManualCardInputType type)? inputTypeChanged,
    TResult Function(String value)? frontChanged,
    TResult Function(String value)? backChanged,
    TResult Function()? frontImagePicked,
    TResult Function()? backImagePicked,
    TResult Function()? frontImageRemoved,
    TResult Function()? backImageRemoved,
    TResult Function(TemporaryFileModel file, bool isFront)? imageUploadSuccess,
    TResult Function(String placeholderId, bool isFront)? imageUploadFailure,
    TResult Function()? fileSizeExceeded,
    TResult Function()? resetText,
    TResult Function()? resetImages,
    TResult Function()? saveCard,
    TResult Function(String value)? universityChanged,
    TResult Function(String value)? aboutChanged,
    TResult Function(bool value)? monetizationToggled,
    TResult Function(String value)? pricingChanged,
    TResult Function()? loadSubmissionData,
    TResult Function(String value)? searchUniversity,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that.deckId);
      case _LoadMoreCards() when loadMoreCards != null:
        return loadMoreCards();
      case _AddCard() when addCard != null:
        return addCard(_that.card);
      case _FileNameChanged() when manualFileNameChanged != null:
        return manualFileNameChanged(_that.name);
      case _DeleteCard() when manualDeleteCard != null:
        return manualDeleteCard(_that.cardId);
      case _Submit() when submit != null:
        return submit();
      case _NextStep() when nextStep != null:
        return nextStep();
      case _PreviousStep() when previousStep != null:
        return previousStep();
      case _Delete() when delete != null:
        return delete();
      case _ClearFailure() when clearFailure != null:
        return clearFailure();
      case _FormReset() when formReset != null:
        return formReset();
      case _EditStarted() when editStarted != null:
        return editStarted(_that.card);
      case _InputTypeChanged() when inputTypeChanged != null:
        return inputTypeChanged(_that.type);
      case _FrontChanged() when frontChanged != null:
        return frontChanged(_that.value);
      case _BackChanged() when backChanged != null:
        return backChanged(_that.value);
      case _FrontImagePicked() when frontImagePicked != null:
        return frontImagePicked();
      case _BackImagePicked() when backImagePicked != null:
        return backImagePicked();
      case _FrontImageRemoved() when frontImageRemoved != null:
        return frontImageRemoved();
      case _BackImageRemoved() when backImageRemoved != null:
        return backImageRemoved();
      case _ImageUploadSuccess() when imageUploadSuccess != null:
        return imageUploadSuccess(_that.file, _that.isFront);
      case _ImageUploadFailure() when imageUploadFailure != null:
        return imageUploadFailure(_that.placeholderId, _that.isFront);
      case _FileSizeExceeded() when fileSizeExceeded != null:
        return fileSizeExceeded();
      case _ResetText() when resetText != null:
        return resetText();
      case _ResetImages() when resetImages != null:
        return resetImages();
      case _SaveCard() when saveCard != null:
        return saveCard();
      case _UniversityChanged() when universityChanged != null:
        return universityChanged(_that.value);
      case _AboutChanged() when aboutChanged != null:
        return aboutChanged(_that.value);
      case _MonetizationToggled() when monetizationToggled != null:
        return monetizationToggled(_that.value);
      case _PricingChanged() when pricingChanged != null:
        return pricingChanged(_that.value);
      case _LoadSubmissionData() when loadSubmissionData != null:
        return loadSubmissionData();
      case _SearchUniversity() when searchUniversity != null:
        return searchUniversity(_that.value);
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
    required TResult Function(int deckId) started,
    required TResult Function() loadMoreCards,
    required TResult Function(DeckManualCard card) addCard,
    required TResult Function(String name) manualFileNameChanged,
    required TResult Function(String cardId) manualDeleteCard,
    required TResult Function() submit,
    required TResult Function() nextStep,
    required TResult Function() previousStep,
    required TResult Function() delete,
    required TResult Function() clearFailure,
    required TResult Function() formReset,
    required TResult Function(DeckManualCard card) editStarted,
    required TResult Function(ManualCardInputType type) inputTypeChanged,
    required TResult Function(String value) frontChanged,
    required TResult Function(String value) backChanged,
    required TResult Function() frontImagePicked,
    required TResult Function() backImagePicked,
    required TResult Function() frontImageRemoved,
    required TResult Function() backImageRemoved,
    required TResult Function(TemporaryFileModel file, bool isFront)
        imageUploadSuccess,
    required TResult Function(String placeholderId, bool isFront)
        imageUploadFailure,
    required TResult Function() fileSizeExceeded,
    required TResult Function() resetText,
    required TResult Function() resetImages,
    required TResult Function() saveCard,
    required TResult Function(String value) universityChanged,
    required TResult Function(String value) aboutChanged,
    required TResult Function(bool value) monetizationToggled,
    required TResult Function(String value) pricingChanged,
    required TResult Function() loadSubmissionData,
    required TResult Function(String value) searchUniversity,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that.deckId);
      case _LoadMoreCards():
        return loadMoreCards();
      case _AddCard():
        return addCard(_that.card);
      case _FileNameChanged():
        return manualFileNameChanged(_that.name);
      case _DeleteCard():
        return manualDeleteCard(_that.cardId);
      case _Submit():
        return submit();
      case _NextStep():
        return nextStep();
      case _PreviousStep():
        return previousStep();
      case _Delete():
        return delete();
      case _ClearFailure():
        return clearFailure();
      case _FormReset():
        return formReset();
      case _EditStarted():
        return editStarted(_that.card);
      case _InputTypeChanged():
        return inputTypeChanged(_that.type);
      case _FrontChanged():
        return frontChanged(_that.value);
      case _BackChanged():
        return backChanged(_that.value);
      case _FrontImagePicked():
        return frontImagePicked();
      case _BackImagePicked():
        return backImagePicked();
      case _FrontImageRemoved():
        return frontImageRemoved();
      case _BackImageRemoved():
        return backImageRemoved();
      case _ImageUploadSuccess():
        return imageUploadSuccess(_that.file, _that.isFront);
      case _ImageUploadFailure():
        return imageUploadFailure(_that.placeholderId, _that.isFront);
      case _FileSizeExceeded():
        return fileSizeExceeded();
      case _ResetText():
        return resetText();
      case _ResetImages():
        return resetImages();
      case _SaveCard():
        return saveCard();
      case _UniversityChanged():
        return universityChanged(_that.value);
      case _AboutChanged():
        return aboutChanged(_that.value);
      case _MonetizationToggled():
        return monetizationToggled(_that.value);
      case _PricingChanged():
        return pricingChanged(_that.value);
      case _LoadSubmissionData():
        return loadSubmissionData();
      case _SearchUniversity():
        return searchUniversity(_that.value);
      case _:
        throw StateError('North umber echo li');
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
    TResult? Function(int deckId)? started,
    TResult? Function()? loadMoreCards,
    TResult? Function(DeckManualCard card)? addCard,
    TResult? Function(String name)? manualFileNameChanged,
    TResult? Function(String cardId)? manualDeleteCard,
    TResult? Function()? submit,
    TResult? Function()? nextStep,
    TResult? Function()? previousStep,
    TResult? Function()? delete,
    TResult? Function()? clearFailure,
    TResult? Function()? formReset,
    TResult? Function(DeckManualCard card)? editStarted,
    TResult? Function(ManualCardInputType type)? inputTypeChanged,
    TResult? Function(String value)? frontChanged,
    TResult? Function(String value)? backChanged,
    TResult? Function()? frontImagePicked,
    TResult? Function()? backImagePicked,
    TResult? Function()? frontImageRemoved,
    TResult? Function()? backImageRemoved,
    TResult? Function(TemporaryFileModel file, bool isFront)?
        imageUploadSuccess,
    TResult? Function(String placeholderId, bool isFront)? imageUploadFailure,
    TResult? Function()? fileSizeExceeded,
    TResult? Function()? resetText,
    TResult? Function()? resetImages,
    TResult? Function()? saveCard,
    TResult? Function(String value)? universityChanged,
    TResult? Function(String value)? aboutChanged,
    TResult? Function(bool value)? monetizationToggled,
    TResult? Function(String value)? pricingChanged,
    TResult? Function()? loadSubmissionData,
    TResult? Function(String value)? searchUniversity,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that.deckId);
      case _LoadMoreCards() when loadMoreCards != null:
        return loadMoreCards();
      case _AddCard() when addCard != null:
        return addCard(_that.card);
      case _FileNameChanged() when manualFileNameChanged != null:
        return manualFileNameChanged(_that.name);
      case _DeleteCard() when manualDeleteCard != null:
        return manualDeleteCard(_that.cardId);
      case _Submit() when submit != null:
        return submit();
      case _NextStep() when nextStep != null:
        return nextStep();
      case _PreviousStep() when previousStep != null:
        return previousStep();
      case _Delete() when delete != null:
        return delete();
      case _ClearFailure() when clearFailure != null:
        return clearFailure();
      case _FormReset() when formReset != null:
        return formReset();
      case _EditStarted() when editStarted != null:
        return editStarted(_that.card);
      case _InputTypeChanged() when inputTypeChanged != null:
        return inputTypeChanged(_that.type);
      case _FrontChanged() when frontChanged != null:
        return frontChanged(_that.value);
      case _BackChanged() when backChanged != null:
        return backChanged(_that.value);
      case _FrontImagePicked() when frontImagePicked != null:
        return frontImagePicked();
      case _BackImagePicked() when backImagePicked != null:
        return backImagePicked();
      case _FrontImageRemoved() when frontImageRemoved != null:
        return frontImageRemoved();
      case _BackImageRemoved() when backImageRemoved != null:
        return backImageRemoved();
      case _ImageUploadSuccess() when imageUploadSuccess != null:
        return imageUploadSuccess(_that.file, _that.isFront);
      case _ImageUploadFailure() when imageUploadFailure != null:
        return imageUploadFailure(_that.placeholderId, _that.isFront);
      case _FileSizeExceeded() when fileSizeExceeded != null:
        return fileSizeExceeded();
      case _ResetText() when resetText != null:
        return resetText();
      case _ResetImages() when resetImages != null:
        return resetImages();
      case _SaveCard() when saveCard != null:
        return saveCard();
      case _UniversityChanged() when universityChanged != null:
        return universityChanged(_that.value);
      case _AboutChanged() when aboutChanged != null:
        return aboutChanged(_that.value);
      case _MonetizationToggled() when monetizationToggled != null:
        return monetizationToggled(_that.value);
      case _PricingChanged() when pricingChanged != null:
        return pricingChanged(_that.value);
      case _LoadSubmissionData() when loadSubmissionData != null:
        return loadSubmissionData();
      case _SearchUniversity() when searchUniversity != null:
        return searchUniversity(_that.value);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Started implements EditDeckEvent {
  const _Started(this.deckId);

  final int deckId;

  /// Create a copy of EditDeckEvent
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
            (identical(other.deckId, deckId) || other.deckId == deckId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, deckId);

  @override
  String toString() {
    return 'EditDeckEvent.started(deckId: $deckId)';
  }
}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) =
      __$StartedCopyWithImpl;
  @useResult
  $Res call({int deckId});
}

/// @nodoc
class __$StartedCopyWithImpl<$Res> implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? deckId = null,
  }) {
    return _then(_Started(
      null == deckId
          ? _self.deckId
          : deckId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _LoadMoreCards implements EditDeckEvent {
  const _LoadMoreCards();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _LoadMoreCards);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Bravo india papa whiskey dune';
  }
}

/// @nodoc

class _AddCard implements EditDeckEvent {
  const _AddCard(this.card);

  final DeckManualCard card;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$AddCardCopyWith<_AddCard> get copyWith =>
      __$AddCardCopyWithImpl<_AddCard>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AddCard &&
            (identical(other.card, card) || other.card == card));
  }

  @override
  int get hashCode => Object.hash(runtimeType, card);

  @override
  String toString() {
    return 'EditDeckEvent.addCard(card: $card)';
  }
}

/// @nodoc
abstract mixin class _$AddCardCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$AddCardCopyWith(_AddCard value, $Res Function(_AddCard) _then) =
      __$AddCardCopyWithImpl;
  @useResult
  $Res call({DeckManualCard card});

  $DeckManualCardCopyWith<$Res> get card;
}

/// @nodoc
class __$AddCardCopyWithImpl<$Res> implements _$AddCardCopyWith<$Res> {
  __$AddCardCopyWithImpl(this._self, this._then);

  final _AddCard _self;
  final $Res Function(_AddCard) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? card = null,
  }) {
    return _then(_AddCard(
      null == card
          ? _self.card
          : card // ignore: cast_nullable_to_non_nullable
              as DeckManualCard,
    ));
  }

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $DeckManualCardCopyWith<$Res> get card {
    return $DeckManualCardCopyWith<$Res>(_self.card, (value) {
      return _then(_self.copyWith(card: value));
    });
  }
}

/// @nodoc

class _FileNameChanged implements EditDeckEvent {
  const _FileNameChanged(this.name);

  final String name;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$FileNameChangedCopyWith<_FileNameChanged> get copyWith =>
      __$FileNameChangedCopyWithImpl<_FileNameChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FileNameChanged &&
            (identical(other.name, name) || other.name == name));
  }

  @override
  int get hashCode => Object.hash(runtimeType, name);

  @override
  String toString() {
    return 'EditDeckEvent.manualFileNameChanged(name: $name)';
  }
}

/// @nodoc
abstract mixin class _$FileNameChangedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$FileNameChangedCopyWith(
          _FileNameChanged value, $Res Function(_FileNameChanged) _then) =
      __$FileNameChangedCopyWithImpl;
  @useResult
  $Res call({String name});
}

/// @nodoc
class __$FileNameChangedCopyWithImpl<$Res>
    implements _$FileNameChangedCopyWith<$Res> {
  __$FileNameChangedCopyWithImpl(this._self, this._then);

  final _FileNameChanged _self;
  final $Res Function(_FileNameChanged) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? name = null,
  }) {
    return _then(_FileNameChanged(
      null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _DeleteCard implements EditDeckEvent {
  const _DeleteCard(this.cardId);

  final String cardId;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$DeleteCardCopyWith<_DeleteCard> get copyWith =>
      __$DeleteCardCopyWithImpl<_DeleteCard>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DeleteCard &&
            (identical(other.cardId, cardId) || other.cardId == cardId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, cardId);

  @override
  String toString() {
    return 'EditDeckEvent.manualDeleteCard(cardId: $cardId)';
  }
}

/// @nodoc
abstract mixin class _$DeleteCardCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$DeleteCardCopyWith(
          _DeleteCard value, $Res Function(_DeleteCard) _then) =
      __$DeleteCardCopyWithImpl;
  @useResult
  $Res call({String cardId});
}

/// @nodoc
class __$DeleteCardCopyWithImpl<$Res> implements _$DeleteCardCopyWith<$Res> {
  __$DeleteCardCopyWithImpl(this._self, this._then);

  final _DeleteCard _self;
  final $Res Function(_DeleteCard) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? cardId = null,
  }) {
    return _then(_DeleteCard(
      null == cardId
          ? _self.cardId
          : cardId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _Submit implements EditDeckEvent {
  const _Submit();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _Submit);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Bravo india papa whisk';
  }
}

/// @nodoc

class _NextStep implements EditDeckEvent {
  const _NextStep();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _NextStep);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'India papa whiskey dune ';
  }
}

/// @nodoc

class _PreviousStep implements EditDeckEvent {
  const _PreviousStep();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _PreviousStep);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Cedar jade river bravo india';
  }
}

/// @nodoc

class _Delete implements EditDeckEvent {
  const _Delete();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _Delete);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Linen slate charlie ju';
  }
}

/// @nodoc

class _ClearFailure implements EditDeckEvent {
  const _ClearFailure();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ClearFailure);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Whiskey dune linen slate cha';
  }
}

/// @nodoc

class _FormReset implements EditDeckEvent {
  const _FormReset();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FormReset);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Uniform birch ivory quart';
  }
}

/// @nodoc

class _EditStarted implements EditDeckEvent {
  const _EditStarted(this.card);

  final DeckManualCard card;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$EditStartedCopyWith<_EditStarted> get copyWith =>
      __$EditStartedCopyWithImpl<_EditStarted>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EditStarted &&
            (identical(other.card, card) || other.card == card));
  }

  @override
  int get hashCode => Object.hash(runtimeType, card);

  @override
  String toString() {
    return 'EditDeckEvent.editStarted(card: $card)';
  }
}

/// @nodoc
abstract mixin class _$EditStartedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$EditStartedCopyWith(
          _EditStarted value, $Res Function(_EditStarted) _then) =
      __$EditStartedCopyWithImpl;
  @useResult
  $Res call({DeckManualCard card});

  $DeckManualCardCopyWith<$Res> get card;
}

/// @nodoc
class __$EditStartedCopyWithImpl<$Res> implements _$EditStartedCopyWith<$Res> {
  __$EditStartedCopyWithImpl(this._self, this._then);

  final _EditStarted _self;
  final $Res Function(_EditStarted) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? card = null,
  }) {
    return _then(_EditStarted(
      null == card
          ? _self.card
          : card // ignore: cast_nullable_to_non_nullable
              as DeckManualCard,
    ));
  }

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $DeckManualCardCopyWith<$Res> get card {
    return $DeckManualCardCopyWith<$Res>(_self.card, (value) {
      return _then(_self.copyWith(card: value));
    });
  }
}

/// @nodoc

class _InputTypeChanged implements EditDeckEvent {
  const _InputTypeChanged(this.type);

  final ManualCardInputType type;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$InputTypeChangedCopyWith<_InputTypeChanged> get copyWith =>
      __$InputTypeChangedCopyWithImpl<_InputTypeChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InputTypeChanged &&
            (identical(other.type, type) || other.type == type));
  }

  @override
  int get hashCode => Object.hash(runtimeType, type);

  @override
  String toString() {
    return 'EditDeckEvent.inputTypeChanged(type: $type)';
  }
}

/// @nodoc
abstract mixin class _$InputTypeChangedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$InputTypeChangedCopyWith(
          _InputTypeChanged value, $Res Function(_InputTypeChanged) _then) =
      __$InputTypeChangedCopyWithImpl;
  @useResult
  $Res call({ManualCardInputType type});
}

/// @nodoc
class __$InputTypeChangedCopyWithImpl<$Res>
    implements _$InputTypeChangedCopyWith<$Res> {
  __$InputTypeChangedCopyWithImpl(this._self, this._then);

  final _InputTypeChanged _self;
  final $Res Function(_InputTypeChanged) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? type = null,
  }) {
    return _then(_InputTypeChanged(
      null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as ManualCardInputType,
    ));
  }
}

/// @nodoc

class _FrontChanged implements EditDeckEvent {
  const _FrontChanged(this.value);

  final String value;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$FrontChangedCopyWith<_FrontChanged> get copyWith =>
      __$FrontChangedCopyWithImpl<_FrontChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FrontChanged &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() {
    return 'EditDeckEvent.frontChanged(value: $value)';
  }
}

/// @nodoc
abstract mixin class _$FrontChangedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$FrontChangedCopyWith(
          _FrontChanged value, $Res Function(_FrontChanged) _then) =
      __$FrontChangedCopyWithImpl;
  @useResult
  $Res call({String value});
}

/// @nodoc
class __$FrontChangedCopyWithImpl<$Res>
    implements _$FrontChangedCopyWith<$Res> {
  __$FrontChangedCopyWithImpl(this._self, this._then);

  final _FrontChanged _self;
  final $Res Function(_FrontChanged) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? value = null,
  }) {
    return _then(_FrontChanged(
      null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _BackChanged implements EditDeckEvent {
  const _BackChanged(this.value);

  final String value;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$BackChangedCopyWith<_BackChanged> get copyWith =>
      __$BackChangedCopyWithImpl<_BackChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BackChanged &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() {
    return 'EditDeckEvent.backChanged(value: $value)';
  }
}

/// @nodoc
abstract mixin class _$BackChangedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$BackChangedCopyWith(
          _BackChanged value, $Res Function(_BackChanged) _then) =
      __$BackChangedCopyWithImpl;
  @useResult
  $Res call({String value});
}

/// @nodoc
class __$BackChangedCopyWithImpl<$Res> implements _$BackChangedCopyWith<$Res> {
  __$BackChangedCopyWithImpl(this._self, this._then);

  final _BackChanged _self;
  final $Res Function(_BackChanged) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? value = null,
  }) {
    return _then(_BackChanged(
      null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _FrontImagePicked implements EditDeckEvent {
  const _FrontImagePicked();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FrontImagePicked);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Lima sierra zulu grove olive val';
  }
}

/// @nodoc

class _BackImagePicked implements EditDeckEvent {
  const _BackImagePicked();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _BackImagePicked);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Umber echo lima sierra zulu gro';
  }
}

/// @nodoc

class _FrontImageRemoved implements EditDeckEvent {
  const _FrontImageRemoved();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FrontImageRemoved);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Xray elm maple topaz delta kilo r';
  }
}

/// @nodoc

class _BackImageRemoved implements EditDeckEvent {
  const _BackImageRemoved();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _BackImageRemoved);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Foxtrot mike tango amber haven p';
  }
}

/// @nodoc

class _ImageUploadSuccess implements EditDeckEvent {
  const _ImageUploadSuccess(this.file, {required this.isFront});

  final TemporaryFileModel file;
  final bool isFront;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$ImageUploadSuccessCopyWith<_ImageUploadSuccess> get copyWith =>
      __$ImageUploadSuccessCopyWithImpl<_ImageUploadSuccess>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ImageUploadSuccess &&
            (identical(other.file, file) || other.file == file) &&
            (identical(other.isFront, isFront) || other.isFront == isFront));
  }

  @override
  int get hashCode => Object.hash(runtimeType, file, isFront);

  @override
  String toString() {
    return 'EditDeckEvent.imageUploadSuccess(file: $file, isFront: $isFront)';
  }
}

/// @nodoc
abstract mixin class _$ImageUploadSuccessCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$ImageUploadSuccessCopyWith(
          _ImageUploadSuccess value, $Res Function(_ImageUploadSuccess) _then) =
      __$ImageUploadSuccessCopyWithImpl;
  @useResult
  $Res call({TemporaryFileModel file, bool isFront});

  $TemporaryFileModelCopyWith<$Res> get file;
}

/// @nodoc
class __$ImageUploadSuccessCopyWithImpl<$Res>
    implements _$ImageUploadSuccessCopyWith<$Res> {
  __$ImageUploadSuccessCopyWithImpl(this._self, this._then);

  final _ImageUploadSuccess _self;
  final $Res Function(_ImageUploadSuccess) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? file = null,
    Object? isFront = null,
  }) {
    return _then(_ImageUploadSuccess(
      null == file
          ? _self.file
          : file // ignore: cast_nullable_to_non_nullable
              as TemporaryFileModel,
      isFront: null == isFront
          ? _self.isFront
          : isFront // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $TemporaryFileModelCopyWith<$Res> get file {
    return $TemporaryFileModelCopyWith<$Res>(_self.file, (value) {
      return _then(_self.copyWith(file: value));
    });
  }
}

/// @nodoc

class _ImageUploadFailure implements EditDeckEvent {
  const _ImageUploadFailure(this.placeholderId, {required this.isFront});

  final String placeholderId;
  final bool isFront;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$ImageUploadFailureCopyWith<_ImageUploadFailure> get copyWith =>
      __$ImageUploadFailureCopyWithImpl<_ImageUploadFailure>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ImageUploadFailure &&
            (identical(other.placeholderId, placeholderId) ||
                other.placeholderId == placeholderId) &&
            (identical(other.isFront, isFront) || other.isFront == isFront));
  }

  @override
  int get hashCode => Object.hash(runtimeType, placeholderId, isFront);

  @override
  String toString() {
    return 'EditDeckEvent.imageUploadFailure(placeholderId: $placeholderId, isFront: $isFront)';
  }
}

/// @nodoc
abstract mixin class _$ImageUploadFailureCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$ImageUploadFailureCopyWith(
          _ImageUploadFailure value, $Res Function(_ImageUploadFailure) _then) =
      __$ImageUploadFailureCopyWithImpl;
  @useResult
  $Res call({String placeholderId, bool isFront});
}

/// @nodoc
class __$ImageUploadFailureCopyWithImpl<$Res>
    implements _$ImageUploadFailureCopyWith<$Res> {
  __$ImageUploadFailureCopyWithImpl(this._self, this._then);

  final _ImageUploadFailure _self;
  final $Res Function(_ImageUploadFailure) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? placeholderId = null,
    Object? isFront = null,
  }) {
    return _then(_ImageUploadFailure(
      null == placeholderId
          ? _self.placeholderId
          : placeholderId // ignore: cast_nullable_to_non_nullable
              as String,
      isFront: null == isFront
          ? _self.isFront
          : isFront // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _FileSizeExceeded implements EditDeckEvent {
  const _FileSizeExceeded();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FileSizeExceeded);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Zulu grove olive vale foxtrot mi';
  }
}

/// @nodoc

class _ResetText implements EditDeckEvent {
  const _ResetText();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ResetText);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Maple topaz delta kilo ro';
  }
}

/// @nodoc

class _ResetImages implements EditDeckEvent {
  const _ResetImages();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ResetImages);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Grove olive vale foxtrot mi';
  }
}

/// @nodoc

class _SaveCard implements EditDeckEvent {
  const _SaveCard();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _SaveCard);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'North umber echo lima si';
  }
}

/// @nodoc

class _UniversityChanged implements EditDeckEvent {
  const _UniversityChanged(this.value);

  final String value;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$UniversityChangedCopyWith<_UniversityChanged> get copyWith =>
      __$UniversityChangedCopyWithImpl<_UniversityChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UniversityChanged &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() {
    return 'EditDeckEvent.universityChanged(value: $value)';
  }
}

/// @nodoc
abstract mixin class _$UniversityChangedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$UniversityChangedCopyWith(
          _UniversityChanged value, $Res Function(_UniversityChanged) _then) =
      __$UniversityChangedCopyWithImpl;
  @useResult
  $Res call({String value});
}

/// @nodoc
class __$UniversityChangedCopyWithImpl<$Res>
    implements _$UniversityChangedCopyWith<$Res> {
  __$UniversityChangedCopyWithImpl(this._self, this._then);

  final _UniversityChanged _self;
  final $Res Function(_UniversityChanged) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? value = null,
  }) {
    return _then(_UniversityChanged(
      null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _AboutChanged implements EditDeckEvent {
  const _AboutChanged(this.value);

  final String value;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$AboutChangedCopyWith<_AboutChanged> get copyWith =>
      __$AboutChangedCopyWithImpl<_AboutChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AboutChanged &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() {
    return 'EditDeckEvent.aboutChanged(value: $value)';
  }
}

/// @nodoc
abstract mixin class _$AboutChangedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$AboutChangedCopyWith(
          _AboutChanged value, $Res Function(_AboutChanged) _then) =
      __$AboutChangedCopyWithImpl;
  @useResult
  $Res call({String value});
}

/// @nodoc
class __$AboutChangedCopyWithImpl<$Res>
    implements _$AboutChangedCopyWith<$Res> {
  __$AboutChangedCopyWithImpl(this._self, this._then);

  final _AboutChanged _self;
  final $Res Function(_AboutChanged) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? value = null,
  }) {
    return _then(_AboutChanged(
      null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _MonetizationToggled implements EditDeckEvent {
  const _MonetizationToggled({required this.value});

  final bool value;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$MonetizationToggledCopyWith<_MonetizationToggled> get copyWith =>
      __$MonetizationToggledCopyWithImpl<_MonetizationToggled>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MonetizationToggled &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() {
    return 'EditDeckEvent.monetizationToggled(value: $value)';
  }
}

/// @nodoc
abstract mixin class _$MonetizationToggledCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$MonetizationToggledCopyWith(_MonetizationToggled value,
          $Res Function(_MonetizationToggled) _then) =
      __$MonetizationToggledCopyWithImpl;
  @useResult
  $Res call({bool value});
}

/// @nodoc
class __$MonetizationToggledCopyWithImpl<$Res>
    implements _$MonetizationToggledCopyWith<$Res> {
  __$MonetizationToggledCopyWithImpl(this._self, this._then);

  final _MonetizationToggled _self;
  final $Res Function(_MonetizationToggled) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? value = null,
  }) {
    return _then(_MonetizationToggled(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _PricingChanged implements EditDeckEvent {
  const _PricingChanged(this.value);

  final String value;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$PricingChangedCopyWith<_PricingChanged> get copyWith =>
      __$PricingChangedCopyWithImpl<_PricingChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PricingChanged &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() {
    return 'EditDeckEvent.pricingChanged(value: $value)';
  }
}

/// @nodoc
abstract mixin class _$PricingChangedCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$PricingChangedCopyWith(
          _PricingChanged value, $Res Function(_PricingChanged) _then) =
      __$PricingChangedCopyWithImpl;
  @useResult
  $Res call({String value});
}

/// @nodoc
class __$PricingChangedCopyWithImpl<$Res>
    implements _$PricingChangedCopyWith<$Res> {
  __$PricingChangedCopyWithImpl(this._self, this._then);

  final _PricingChanged _self;
  final $Res Function(_PricingChanged) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? value = null,
  }) {
    return _then(_PricingChanged(
      null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _LoadSubmissionData implements EditDeckEvent {
  const _LoadSubmissionData();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _LoadSubmissionData);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'Foxtrot mike tango amber haven pea';
  }
}

/// @nodoc

class _SearchUniversity implements EditDeckEvent {
  const _SearchUniversity(this.value);

  final String value;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$SearchUniversityCopyWith<_SearchUniversity> get copyWith =>
      __$SearchUniversityCopyWithImpl<_SearchUniversity>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SearchUniversity &&
            (identical(other.value, value) || other.value == value));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() {
    return 'EditDeckEvent.searchUniversity(value: $value)';
  }
}

/// @nodoc
abstract mixin class _$SearchUniversityCopyWith<$Res>
    implements $EditDeckEventCopyWith<$Res> {
  factory _$SearchUniversityCopyWith(
          _SearchUniversity value, $Res Function(_SearchUniversity) _then) =
      __$SearchUniversityCopyWithImpl;
  @useResult
  $Res call({String value});
}

/// @nodoc
class __$SearchUniversityCopyWithImpl<$Res>
    implements _$SearchUniversityCopyWith<$Res> {
  __$SearchUniversityCopyWithImpl(this._self, this._then);

  final _SearchUniversity _self;
  final $Res Function(_SearchUniversity) _then;

  /// Create a copy of EditDeckEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  $Res call({
    Object? value = null,
  }) {
    return _then(_SearchUniversity(
      null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$EditDeckState {
  CourseModel get initialDeck;
  LoadingStatus get loadingStatus;
  List<DeckManualCard> get cards;
  FileNameFieldModel get fileName;
  EditDeckStatus get status;
  ManualCardInputType get inputType;
  ManualCardFrontFieldModel get frontInput;
  BackInput get backInput;
  TemporaryFileModel? get frontImage;
  TemporaryFileModel? get backImage;
  String? get editingCardId;
  String? get existingFrontImageUrl;
  String? get existingBackImageUrl;
  SomeFailure? get failure;
  bool get hasMoreCards;
  int get cardsCount;
  LoadingStatus get universityLoadingStatus; // Step navigation
  int get step; // Submission info
  UniversityFieldModel get university;
  DescriptionFieldModel get about;
  PriceFieldModel get pricing;
  bool get isMonetized;
  List<String> get universities;
  List<String> get searchUniversities;
  List<String> get pricingOptions;
  bool get isLoadingPricing;
  bool get showPrice;
  List<int> get deletedCardIds;
  String get universitySearchValue;
  SomeFailure? get universityFailure;

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  $EditDeckStateCopyWith<EditDeckState> get copyWith =>
      _$EditDeckStateCopyWithImpl<EditDeckState>(
          this as EditDeckState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EditDeckState &&
            (identical(other.initialDeck, initialDeck) ||
                other.initialDeck == initialDeck) &&
            (identical(other.loadingStatus, loadingStatus) ||
                other.loadingStatus == loadingStatus) &&
            const DeepCollectionEquality().equals(other.cards, cards) &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.inputType, inputType) ||
                other.inputType == inputType) &&
            (identical(other.frontInput, frontInput) ||
                other.frontInput == frontInput) &&
            (identical(other.backInput, backInput) ||
                other.backInput == backInput) &&
            (identical(other.frontImage, frontImage) ||
                other.frontImage == frontImage) &&
            (identical(other.backImage, backImage) ||
                other.backImage == backImage) &&
            (identical(other.editingCardId, editingCardId) ||
                other.editingCardId == editingCardId) &&
            (identical(other.existingFrontImageUrl, existingFrontImageUrl) ||
                other.existingFrontImageUrl == existingFrontImageUrl) &&
            (identical(other.existingBackImageUrl, existingBackImageUrl) ||
                other.existingBackImageUrl == existingBackImageUrl) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.hasMoreCards, hasMoreCards) ||
                other.hasMoreCards == hasMoreCards) &&
            (identical(other.cardsCount, cardsCount) ||
                other.cardsCount == cardsCount) &&
            (identical(
                    other.universityLoadingStatus, universityLoadingStatus) ||
                other.universityLoadingStatus == universityLoadingStatus) &&
            (identical(other.step, step) || other.step == step) &&
            (identical(other.university, university) ||
                other.university == university) &&
            (identical(other.about, about) || other.about == about) &&
            (identical(other.pricing, pricing) || other.pricing == pricing) &&
            (identical(other.isMonetized, isMonetized) ||
                other.isMonetized == isMonetized) &&
            const DeepCollectionEquality()
                .equals(other.universities, universities) &&
            const DeepCollectionEquality()
                .equals(other.searchUniversities, searchUniversities) &&
            const DeepCollectionEquality()
                .equals(other.pricingOptions, pricingOptions) &&
            (identical(other.isLoadingPricing, isLoadingPricing) ||
                other.isLoadingPricing == isLoadingPricing) &&
            (identical(other.showPrice, showPrice) ||
                other.showPrice == showPrice) &&
            const DeepCollectionEquality()
                .equals(other.deletedCardIds, deletedCardIds) &&
            (identical(other.universitySearchValue, universitySearchValue) ||
                other.universitySearchValue == universitySearchValue) &&
            (identical(other.universityFailure, universityFailure) ||
                other.universityFailure == universityFailure));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        initialDeck,
        loadingStatus,
        const DeepCollectionEquality().hash(cards),
        fileName,
        status,
        inputType,
        frontInput,
        backInput,
        frontImage,
        backImage,
        editingCardId,
        existingFrontImageUrl,
        existingBackImageUrl,
        failure,
        hasMoreCards,
        cardsCount,
        universityLoadingStatus,
        step,
        university,
        about,
        pricing,
        isMonetized,
        const DeepCollectionEquality().hash(universities),
        const DeepCollectionEquality().hash(searchUniversities),
        const DeepCollectionEquality().hash(pricingOptions),
        isLoadingPricing,
        showPrice,
        const DeepCollectionEquality().hash(deletedCardIds),
        universitySearchValue,
        universityFailure
      ]);

  @override
  String toString() {
    return 'EditDeckState(initialDeck: $initialDeck, loadingStatus: $loadingStatus, cards: $cards, fileName: $fileName, status: $status, inputType: $inputType, frontInput: $frontInput, backInput: $backInput, frontImage: $frontImage, backImage: $backImage, editingCardId: $editingCardId, existingFrontImageUrl: $existingFrontImageUrl, existingBackImageUrl: $existingBackImageUrl, failure: $failure, hasMoreCards: $hasMoreCards, cardsCount: $cardsCount, universityLoadingStatus: $universityLoadingStatus, step: $step, university: $university, about: $about, pricing: $pricing, isMonetized: $isMonetized, universities: $universities, searchUniversities: $searchUniversities, pricingOptions: $pricingOptions, isLoadingPricing: $isLoadingPricing, showPrice: $showPrice, deletedCardIds: $deletedCardIds, universitySearchValue: $universitySearchValue, universityFailure: $universityFailure)';
  }
}

/// @nodoc
abstract mixin class $EditDeckStateCopyWith<$Res> {
  factory $EditDeckStateCopyWith(
          EditDeckState value, $Res Function(EditDeckState) _then) =
      _$EditDeckStateCopyWithImpl;
  @useResult
  $Res call(
      {CourseModel initialDeck,
      LoadingStatus loadingStatus,
      List<DeckManualCard> cards,
      FileNameFieldModel fileName,
      EditDeckStatus status,
      ManualCardInputType inputType,
      ManualCardFrontFieldModel frontInput,
      BackInput backInput,
      TemporaryFileModel? frontImage,
      TemporaryFileModel? backImage,
      String? editingCardId,
      String? existingFrontImageUrl,
      String? existingBackImageUrl,
      SomeFailure? failure,
      bool hasMoreCards,
      int cardsCount,
      LoadingStatus universityLoadingStatus,
      int step,
      UniversityFieldModel university,
      DescriptionFieldModel about,
      PriceFieldModel pricing,
      bool isMonetized,
      List<String> universities,
      List<String> searchUniversities,
      List<String> pricingOptions,
      bool isLoadingPricing,
      bool showPrice,
      List<int> deletedCardIds,
      String universitySearchValue,
      SomeFailure? universityFailure});

  $CourseModelCopyWith<$Res> get initialDeck;
  $TemporaryFileModelCopyWith<$Res>? get frontImage;
  $TemporaryFileModelCopyWith<$Res>? get backImage;
}

/// @nodoc
class _$EditDeckStateCopyWithImpl<$Res>
    implements $EditDeckStateCopyWith<$Res> {
  _$EditDeckStateCopyWithImpl(this._self, this._then);

  final EditDeckState _self;
  final $Res Function(EditDeckState) _then;

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('Uniform birch iv')
  @override
  $Res call({
    Object? initialDeck = null,
    Object? loadingStatus = null,
    Object? cards = null,
    Object? fileName = null,
    Object? status = null,
    Object? inputType = null,
    Object? frontInput = null,
    Object? backInput = null,
    Object? frontImage = freezed,
    Object? backImage = freezed,
    Object? editingCardId = freezed,
    Object? existingFrontImageUrl = freezed,
    Object? existingBackImageUrl = freezed,
    Object? failure = freezed,
    Object? hasMoreCards = null,
    Object? cardsCount = null,
    Object? universityLoadingStatus = null,
    Object? step = null,
    Object? university = null,
    Object? about = null,
    Object? pricing = null,
    Object? isMonetized = null,
    Object? universities = null,
    Object? searchUniversities = null,
    Object? pricingOptions = null,
    Object? isLoadingPricing = null,
    Object? showPrice = null,
    Object? deletedCardIds = null,
    Object? universitySearchValue = null,
    Object? universityFailure = freezed,
  }) {
    return _then(_self.copyWith(
      initialDeck: null == initialDeck
          ? _self.initialDeck
          : initialDeck // ignore: cast_nullable_to_non_nullable
              as CourseModel,
      loadingStatus: null == loadingStatus
          ? _self.loadingStatus
          : loadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      cards: null == cards
          ? _self.cards
          : cards // ignore: cast_nullable_to_non_nullable
              as List<DeckManualCard>,
      fileName: null == fileName
          ? _self.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as FileNameFieldModel,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as EditDeckStatus,
      inputType: null == inputType
          ? _self.inputType
          : inputType // ignore: cast_nullable_to_non_nullable
              as ManualCardInputType,
      frontInput: null == frontInput
          ? _self.frontInput
          : frontInput // ignore: cast_nullable_to_non_nullable
              as ManualCardFrontFieldModel,
      backInput: null == backInput
          ? _self.backInput
          : backInput // ignore: cast_nullable_to_non_nullable
              as BackInput,
      frontImage: freezed == frontImage
          ? _self.frontImage
          : frontImage // ignore: cast_nullable_to_non_nullable
              as TemporaryFileModel?,
      backImage: freezed == backImage
          ? _self.backImage
          : backImage // ignore: cast_nullable_to_non_nullable
              as TemporaryFileModel?,
      editingCardId: freezed == editingCardId
          ? _self.editingCardId
          : editingCardId // ignore: cast_nullable_to_non_nullable
              as String?,
      existingFrontImageUrl: freezed == existingFrontImageUrl
          ? _self.existingFrontImageUrl
          : existingFrontImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      existingBackImageUrl: freezed == existingBackImageUrl
          ? _self.existingBackImageUrl
          : existingBackImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      hasMoreCards: null == hasMoreCards
          ? _self.hasMoreCards
          : hasMoreCards // ignore: cast_nullable_to_non_nullable
              as bool,
      cardsCount: null == cardsCount
          ? _self.cardsCount
          : cardsCount // ignore: cast_nullable_to_non_nullable
              as int,
      universityLoadingStatus: null == universityLoadingStatus
          ? _self.universityLoadingStatus
          : universityLoadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      step: null == step
          ? _self.step
          : step // ignore: cast_nullable_to_non_nullable
              as int,
      university: null == university
          ? _self.university
          : university // ignore: cast_nullable_to_non_nullable
              as UniversityFieldModel,
      about: null == about
          ? _self.about
          : about // ignore: cast_nullable_to_non_nullable
              as DescriptionFieldModel,
      pricing: null == pricing
          ? _self.pricing
          : pricing // ignore: cast_nullable_to_non_nullable
              as PriceFieldModel,
      isMonetized: null == isMonetized
          ? _self.isMonetized
          : isMonetized // ignore: cast_nullable_to_non_nullable
              as bool,
      universities: null == universities
          ? _self.universities
          : universities // ignore: cast_nullable_to_non_nullable
              as List<String>,
      searchUniversities: null == searchUniversities
          ? _self.searchUniversities
          : searchUniversities // ignore: cast_nullable_to_non_nullable
              as List<String>,
      pricingOptions: null == pricingOptions
          ? _self.pricingOptions
          : pricingOptions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isLoadingPricing: null == isLoadingPricing
          ? _self.isLoadingPricing
          : isLoadingPricing // ignore: cast_nullable_to_non_nullable
              as bool,
      showPrice: null == showPrice
          ? _self.showPrice
          : showPrice // ignore: cast_nullable_to_non_nullable
              as bool,
      deletedCardIds: null == deletedCardIds
          ? _self.deletedCardIds
          : deletedCardIds // ignore: cast_nullable_to_non_nullable
              as List<int>,
      universitySearchValue: null == universitySearchValue
          ? _self.universitySearchValue
          : universitySearchValue // ignore: cast_nullable_to_non_nullable
              as String,
      universityFailure: freezed == universityFailure
          ? _self.universityFailure
          : universityFailure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $CourseModelCopyWith<$Res> get initialDeck {
    return $CourseModelCopyWith<$Res>(_self.initialDeck, (value) {
      return _then(_self.copyWith(initialDeck: value));
    });
  }

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $TemporaryFileModelCopyWith<$Res>? get frontImage {
    if (_self.frontImage == null) {
      return null;
    }

    return $TemporaryFileModelCopyWith<$Res>(_self.frontImage!, (value) {
      return _then(_self.copyWith(frontImage: value));
    });
  }

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $TemporaryFileModelCopyWith<$Res>? get backImage {
    if (_self.backImage == null) {
      return null;
    }

    return $TemporaryFileModelCopyWith<$Res>(_self.backImage!, (value) {
      return _then(_self.copyWith(backImage: value));
    });
  }
}

/// Adds pattern-matching-related methods to [EditDeckState].
extension EditDeckStatePatterns on EditDeckState {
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
    TResult Function(_EditDeckState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EditDeckState() when $default != null:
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
    TResult Function(_EditDeckState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditDeckState():
        return $default(_that);
      case _:
        throw StateError('North umber echo li');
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
    TResult? Function(_EditDeckState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditDeckState() when $default != null:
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
            CourseModel initialDeck,
            LoadingStatus loadingStatus,
            List<DeckManualCard> cards,
            FileNameFieldModel fileName,
            EditDeckStatus status,
            ManualCardInputType inputType,
            ManualCardFrontFieldModel frontInput,
            BackInput backInput,
            TemporaryFileModel? frontImage,
            TemporaryFileModel? backImage,
            String? editingCardId,
            String? existingFrontImageUrl,
            String? existingBackImageUrl,
            SomeFailure? failure,
            bool hasMoreCards,
            int cardsCount,
            LoadingStatus universityLoadingStatus,
            int step,
            UniversityFieldModel university,
            DescriptionFieldModel about,
            PriceFieldModel pricing,
            bool isMonetized,
            List<String> universities,
            List<String> searchUniversities,
            List<String> pricingOptions,
            bool isLoadingPricing,
            bool showPrice,
            List<int> deletedCardIds,
            String universitySearchValue,
            SomeFailure? universityFailure)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EditDeckState() when $default != null:
        return $default(
            _that.initialDeck,
            _that.loadingStatus,
            _that.cards,
            _that.fileName,
            _that.status,
            _that.inputType,
            _that.frontInput,
            _that.backInput,
            _that.frontImage,
            _that.backImage,
            _that.editingCardId,
            _that.existingFrontImageUrl,
            _that.existingBackImageUrl,
            _that.failure,
            _that.hasMoreCards,
            _that.cardsCount,
            _that.universityLoadingStatus,
            _that.step,
            _that.university,
            _that.about,
            _that.pricing,
            _that.isMonetized,
            _that.universities,
            _that.searchUniversities,
            _that.pricingOptions,
            _that.isLoadingPricing,
            _that.showPrice,
            _that.deletedCardIds,
            _that.universitySearchValue,
            _that.universityFailure);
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
            CourseModel initialDeck,
            LoadingStatus loadingStatus,
            List<DeckManualCard> cards,
            FileNameFieldModel fileName,
            EditDeckStatus status,
            ManualCardInputType inputType,
            ManualCardFrontFieldModel frontInput,
            BackInput backInput,
            TemporaryFileModel? frontImage,
            TemporaryFileModel? backImage,
            String? editingCardId,
            String? existingFrontImageUrl,
            String? existingBackImageUrl,
            SomeFailure? failure,
            bool hasMoreCards,
            int cardsCount,
            LoadingStatus universityLoadingStatus,
            int step,
            UniversityFieldModel university,
            DescriptionFieldModel about,
            PriceFieldModel pricing,
            bool isMonetized,
            List<String> universities,
            List<String> searchUniversities,
            List<String> pricingOptions,
            bool isLoadingPricing,
            bool showPrice,
            List<int> deletedCardIds,
            String universitySearchValue,
            SomeFailure? universityFailure)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditDeckState():
        return $default(
            _that.initialDeck,
            _that.loadingStatus,
            _that.cards,
            _that.fileName,
            _that.status,
            _that.inputType,
            _that.frontInput,
            _that.backInput,
            _that.frontImage,
            _that.backImage,
            _that.editingCardId,
            _that.existingFrontImageUrl,
            _that.existingBackImageUrl,
            _that.failure,
            _that.hasMoreCards,
            _that.cardsCount,
            _that.universityLoadingStatus,
            _that.step,
            _that.university,
            _that.about,
            _that.pricing,
            _that.isMonetized,
            _that.universities,
            _that.searchUniversities,
            _that.pricingOptions,
            _that.isLoadingPricing,
            _that.showPrice,
            _that.deletedCardIds,
            _that.universitySearchValue,
            _that.universityFailure);
      case _:
        throw StateError('North umber echo li');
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
            CourseModel initialDeck,
            LoadingStatus loadingStatus,
            List<DeckManualCard> cards,
            FileNameFieldModel fileName,
            EditDeckStatus status,
            ManualCardInputType inputType,
            ManualCardFrontFieldModel frontInput,
            BackInput backInput,
            TemporaryFileModel? frontImage,
            TemporaryFileModel? backImage,
            String? editingCardId,
            String? existingFrontImageUrl,
            String? existingBackImageUrl,
            SomeFailure? failure,
            bool hasMoreCards,
            int cardsCount,
            LoadingStatus universityLoadingStatus,
            int step,
            UniversityFieldModel university,
            DescriptionFieldModel about,
            PriceFieldModel pricing,
            bool isMonetized,
            List<String> universities,
            List<String> searchUniversities,
            List<String> pricingOptions,
            bool isLoadingPricing,
            bool showPrice,
            List<int> deletedCardIds,
            String universitySearchValue,
            SomeFailure? universityFailure)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditDeckState() when $default != null:
        return $default(
            _that.initialDeck,
            _that.loadingStatus,
            _that.cards,
            _that.fileName,
            _that.status,
            _that.inputType,
            _that.frontInput,
            _that.backInput,
            _that.frontImage,
            _that.backImage,
            _that.editingCardId,
            _that.existingFrontImageUrl,
            _that.existingBackImageUrl,
            _that.failure,
            _that.hasMoreCards,
            _that.cardsCount,
            _that.universityLoadingStatus,
            _that.step,
            _that.university,
            _that.about,
            _that.pricing,
            _that.isMonetized,
            _that.universities,
            _that.searchUniversities,
            _that.pricingOptions,
            _that.isLoadingPricing,
            _that.showPrice,
            _that.deletedCardIds,
            _that.universitySearchValue,
            _that.universityFailure);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _EditDeckState extends EditDeckState {
  const _EditDeckState(
      {required this.initialDeck,
      this.loadingStatus = LoadingStatus.initial,
      final List<DeckManualCard> cards = const [],
      this.fileName = const FileNameFieldModel.pure(),
      this.status = EditDeckStatus.initial,
      this.inputType = ManualCardInputType.text,
      this.frontInput = const ManualCardFrontFieldModel.pure(),
      this.backInput = const BackInput.pure(),
      this.frontImage,
      this.backImage,
      this.editingCardId,
      this.existingFrontImageUrl,
      this.existingBackImageUrl,
      this.failure,
      this.hasMoreCards = true,
      this.cardsCount = 0,
      this.universityLoadingStatus = LoadingStatus.initial,
      this.step = 1,
      this.university = const UniversityFieldModel.pure(),
      this.about = const DescriptionFieldModel.pure(),
      this.pricing = const PriceFieldModel.pure(),
      this.isMonetized = false,
      final List<String> universities = const [],
      final List<String> searchUniversities = const [],
      final List<String> pricingOptions = const [],
      this.isLoadingPricing = false,
      this.showPrice = false,
      final List<int> deletedCardIds = const [],
      this.universitySearchValue = '',
      this.universityFailure})
      : _cards = cards,
        _universities = universities,
        _searchUniversities = searchUniversities,
        _pricingOptions = pricingOptions,
        _deletedCardIds = deletedCardIds,
        super._();

  @override
  final CourseModel initialDeck;
  @override
  @JsonKey()
  final LoadingStatus loadingStatus;
  final List<DeckManualCard> _cards;
  @override
  @JsonKey()
  List<DeckManualCard> get cards {
    if (_cards is EqualUnmodifiableListView) return _cards;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_cards);
  }

  @override
  @JsonKey()
  final FileNameFieldModel fileName;
  @override
  @JsonKey()
  final EditDeckStatus status;
  @override
  @JsonKey()
  final ManualCardInputType inputType;
  @override
  @JsonKey()
  final ManualCardFrontFieldModel frontInput;
  @override
  @JsonKey()
  final BackInput backInput;
  @override
  final TemporaryFileModel? frontImage;
  @override
  final TemporaryFileModel? backImage;
  @override
  final String? editingCardId;
  @override
  final String? existingFrontImageUrl;
  @override
  final String? existingBackImageUrl;
  @override
  final SomeFailure? failure;
  @override
  @JsonKey()
  final bool hasMoreCards;
  @override
  @JsonKey()
  final int cardsCount;
  @override
  @JsonKey()
  final LoadingStatus universityLoadingStatus;
// Step navigation
  @override
  @JsonKey()
  final int step;
// Submission info
  @override
  @JsonKey()
  final UniversityFieldModel university;
  @override
  @JsonKey()
  final DescriptionFieldModel about;
  @override
  @JsonKey()
  final PriceFieldModel pricing;
  @override
  @JsonKey()
  final bool isMonetized;
  final List<String> _universities;
  @override
  @JsonKey()
  List<String> get universities {
    if (_universities is EqualUnmodifiableListView) return _universities;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_universities);
  }

  final List<String> _searchUniversities;
  @override
  @JsonKey()
  List<String> get searchUniversities {
    if (_searchUniversities is EqualUnmodifiableListView)
      return _searchUniversities;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_searchUniversities);
  }

  final List<String> _pricingOptions;
  @override
  @JsonKey()
  List<String> get pricingOptions {
    if (_pricingOptions is EqualUnmodifiableListView) return _pricingOptions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_pricingOptions);
  }

  @override
  @JsonKey()
  final bool isLoadingPricing;
  @override
  @JsonKey()
  final bool showPrice;
  final List<int> _deletedCardIds;
  @override
  @JsonKey()
  List<int> get deletedCardIds {
    if (_deletedCardIds is EqualUnmodifiableListView) return _deletedCardIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_deletedCardIds);
  }

  @override
  @JsonKey()
  final String universitySearchValue;
  @override
  final SomeFailure? universityFailure;

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('Uniform birch iv')
  _$EditDeckStateCopyWith<_EditDeckState> get copyWith =>
      __$EditDeckStateCopyWithImpl<_EditDeckState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EditDeckState &&
            (identical(other.initialDeck, initialDeck) ||
                other.initialDeck == initialDeck) &&
            (identical(other.loadingStatus, loadingStatus) ||
                other.loadingStatus == loadingStatus) &&
            const DeepCollectionEquality().equals(other._cards, _cards) &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.inputType, inputType) ||
                other.inputType == inputType) &&
            (identical(other.frontInput, frontInput) ||
                other.frontInput == frontInput) &&
            (identical(other.backInput, backInput) ||
                other.backInput == backInput) &&
            (identical(other.frontImage, frontImage) ||
                other.frontImage == frontImage) &&
            (identical(other.backImage, backImage) ||
                other.backImage == backImage) &&
            (identical(other.editingCardId, editingCardId) ||
                other.editingCardId == editingCardId) &&
            (identical(other.existingFrontImageUrl, existingFrontImageUrl) ||
                other.existingFrontImageUrl == existingFrontImageUrl) &&
            (identical(other.existingBackImageUrl, existingBackImageUrl) ||
                other.existingBackImageUrl == existingBackImageUrl) &&
            (identical(other.failure, failure) || other.failure == failure) &&
            (identical(other.hasMoreCards, hasMoreCards) ||
                other.hasMoreCards == hasMoreCards) &&
            (identical(other.cardsCount, cardsCount) ||
                other.cardsCount == cardsCount) &&
            (identical(
                    other.universityLoadingStatus, universityLoadingStatus) ||
                other.universityLoadingStatus == universityLoadingStatus) &&
            (identical(other.step, step) || other.step == step) &&
            (identical(other.university, university) ||
                other.university == university) &&
            (identical(other.about, about) || other.about == about) &&
            (identical(other.pricing, pricing) || other.pricing == pricing) &&
            (identical(other.isMonetized, isMonetized) ||
                other.isMonetized == isMonetized) &&
            const DeepCollectionEquality()
                .equals(other._universities, _universities) &&
            const DeepCollectionEquality()
                .equals(other._searchUniversities, _searchUniversities) &&
            const DeepCollectionEquality()
                .equals(other._pricingOptions, _pricingOptions) &&
            (identical(other.isLoadingPricing, isLoadingPricing) ||
                other.isLoadingPricing == isLoadingPricing) &&
            (identical(other.showPrice, showPrice) ||
                other.showPrice == showPrice) &&
            const DeepCollectionEquality()
                .equals(other._deletedCardIds, _deletedCardIds) &&
            (identical(other.universitySearchValue, universitySearchValue) ||
                other.universitySearchValue == universitySearchValue) &&
            (identical(other.universityFailure, universityFailure) ||
                other.universityFailure == universityFailure));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        initialDeck,
        loadingStatus,
        const DeepCollectionEquality().hash(_cards),
        fileName,
        status,
        inputType,
        frontInput,
        backInput,
        frontImage,
        backImage,
        editingCardId,
        existingFrontImageUrl,
        existingBackImageUrl,
        failure,
        hasMoreCards,
        cardsCount,
        universityLoadingStatus,
        step,
        university,
        about,
        pricing,
        isMonetized,
        const DeepCollectionEquality().hash(_universities),
        const DeepCollectionEquality().hash(_searchUniversities),
        const DeepCollectionEquality().hash(_pricingOptions),
        isLoadingPricing,
        showPrice,
        const DeepCollectionEquality().hash(_deletedCardIds),
        universitySearchValue,
        universityFailure
      ]);

  @override
  String toString() {
    return 'EditDeckState(initialDeck: $initialDeck, loadingStatus: $loadingStatus, cards: $cards, fileName: $fileName, status: $status, inputType: $inputType, frontInput: $frontInput, backInput: $backInput, frontImage: $frontImage, backImage: $backImage, editingCardId: $editingCardId, existingFrontImageUrl: $existingFrontImageUrl, existingBackImageUrl: $existingBackImageUrl, failure: $failure, hasMoreCards: $hasMoreCards, cardsCount: $cardsCount, universityLoadingStatus: $universityLoadingStatus, step: $step, university: $university, about: $about, pricing: $pricing, isMonetized: $isMonetized, universities: $universities, searchUniversities: $searchUniversities, pricingOptions: $pricingOptions, isLoadingPricing: $isLoadingPricing, showPrice: $showPrice, deletedCardIds: $deletedCardIds, universitySearchValue: $universitySearchValue, universityFailure: $universityFailure)';
  }
}

/// @nodoc
abstract mixin class _$EditDeckStateCopyWith<$Res>
    implements $EditDeckStateCopyWith<$Res> {
  factory _$EditDeckStateCopyWith(
          _EditDeckState value, $Res Function(_EditDeckState) _then) =
      __$EditDeckStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {CourseModel initialDeck,
      LoadingStatus loadingStatus,
      List<DeckManualCard> cards,
      FileNameFieldModel fileName,
      EditDeckStatus status,
      ManualCardInputType inputType,
      ManualCardFrontFieldModel frontInput,
      BackInput backInput,
      TemporaryFileModel? frontImage,
      TemporaryFileModel? backImage,
      String? editingCardId,
      String? existingFrontImageUrl,
      String? existingBackImageUrl,
      SomeFailure? failure,
      bool hasMoreCards,
      int cardsCount,
      LoadingStatus universityLoadingStatus,
      int step,
      UniversityFieldModel university,
      DescriptionFieldModel about,
      PriceFieldModel pricing,
      bool isMonetized,
      List<String> universities,
      List<String> searchUniversities,
      List<String> pricingOptions,
      bool isLoadingPricing,
      bool showPrice,
      List<int> deletedCardIds,
      String universitySearchValue,
      SomeFailure? universityFailure});

  @override
  $CourseModelCopyWith<$Res> get initialDeck;
  @override
  $TemporaryFileModelCopyWith<$Res>? get frontImage;
  @override
  $TemporaryFileModelCopyWith<$Res>? get backImage;
}

/// @nodoc
class __$EditDeckStateCopyWithImpl<$Res>
    implements _$EditDeckStateCopyWith<$Res> {
  __$EditDeckStateCopyWithImpl(this._self, this._then);

  final _EditDeckState _self;
  final $Res Function(_EditDeckState) _then;

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $Res call({
    Object? initialDeck = null,
    Object? loadingStatus = null,
    Object? cards = null,
    Object? fileName = null,
    Object? status = null,
    Object? inputType = null,
    Object? frontInput = null,
    Object? backInput = null,
    Object? frontImage = freezed,
    Object? backImage = freezed,
    Object? editingCardId = freezed,
    Object? existingFrontImageUrl = freezed,
    Object? existingBackImageUrl = freezed,
    Object? failure = freezed,
    Object? hasMoreCards = null,
    Object? cardsCount = null,
    Object? universityLoadingStatus = null,
    Object? step = null,
    Object? university = null,
    Object? about = null,
    Object? pricing = null,
    Object? isMonetized = null,
    Object? universities = null,
    Object? searchUniversities = null,
    Object? pricingOptions = null,
    Object? isLoadingPricing = null,
    Object? showPrice = null,
    Object? deletedCardIds = null,
    Object? universitySearchValue = null,
    Object? universityFailure = freezed,
  }) {
    return _then(_EditDeckState(
      initialDeck: null == initialDeck
          ? _self.initialDeck
          : initialDeck // ignore: cast_nullable_to_non_nullable
              as CourseModel,
      loadingStatus: null == loadingStatus
          ? _self.loadingStatus
          : loadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      cards: null == cards
          ? _self._cards
          : cards // ignore: cast_nullable_to_non_nullable
              as List<DeckManualCard>,
      fileName: null == fileName
          ? _self.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as FileNameFieldModel,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as EditDeckStatus,
      inputType: null == inputType
          ? _self.inputType
          : inputType // ignore: cast_nullable_to_non_nullable
              as ManualCardInputType,
      frontInput: null == frontInput
          ? _self.frontInput
          : frontInput // ignore: cast_nullable_to_non_nullable
              as ManualCardFrontFieldModel,
      backInput: null == backInput
          ? _self.backInput
          : backInput // ignore: cast_nullable_to_non_nullable
              as BackInput,
      frontImage: freezed == frontImage
          ? _self.frontImage
          : frontImage // ignore: cast_nullable_to_non_nullable
              as TemporaryFileModel?,
      backImage: freezed == backImage
          ? _self.backImage
          : backImage // ignore: cast_nullable_to_non_nullable
              as TemporaryFileModel?,
      editingCardId: freezed == editingCardId
          ? _self.editingCardId
          : editingCardId // ignore: cast_nullable_to_non_nullable
              as String?,
      existingFrontImageUrl: freezed == existingFrontImageUrl
          ? _self.existingFrontImageUrl
          : existingFrontImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      existingBackImageUrl: freezed == existingBackImageUrl
          ? _self.existingBackImageUrl
          : existingBackImageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      failure: freezed == failure
          ? _self.failure
          : failure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
      hasMoreCards: null == hasMoreCards
          ? _self.hasMoreCards
          : hasMoreCards // ignore: cast_nullable_to_non_nullable
              as bool,
      cardsCount: null == cardsCount
          ? _self.cardsCount
          : cardsCount // ignore: cast_nullable_to_non_nullable
              as int,
      universityLoadingStatus: null == universityLoadingStatus
          ? _self.universityLoadingStatus
          : universityLoadingStatus // ignore: cast_nullable_to_non_nullable
              as LoadingStatus,
      step: null == step
          ? _self.step
          : step // ignore: cast_nullable_to_non_nullable
              as int,
      university: null == university
          ? _self.university
          : university // ignore: cast_nullable_to_non_nullable
              as UniversityFieldModel,
      about: null == about
          ? _self.about
          : about // ignore: cast_nullable_to_non_nullable
              as DescriptionFieldModel,
      pricing: null == pricing
          ? _self.pricing
          : pricing // ignore: cast_nullable_to_non_nullable
              as PriceFieldModel,
      isMonetized: null == isMonetized
          ? _self.isMonetized
          : isMonetized // ignore: cast_nullable_to_non_nullable
              as bool,
      universities: null == universities
          ? _self._universities
          : universities // ignore: cast_nullable_to_non_nullable
              as List<String>,
      searchUniversities: null == searchUniversities
          ? _self._searchUniversities
          : searchUniversities // ignore: cast_nullable_to_non_nullable
              as List<String>,
      pricingOptions: null == pricingOptions
          ? _self._pricingOptions
          : pricingOptions // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isLoadingPricing: null == isLoadingPricing
          ? _self.isLoadingPricing
          : isLoadingPricing // ignore: cast_nullable_to_non_nullable
              as bool,
      showPrice: null == showPrice
          ? _self.showPrice
          : showPrice // ignore: cast_nullable_to_non_nullable
              as bool,
      deletedCardIds: null == deletedCardIds
          ? _self._deletedCardIds
          : deletedCardIds // ignore: cast_nullable_to_non_nullable
              as List<int>,
      universitySearchValue: null == universitySearchValue
          ? _self.universitySearchValue
          : universitySearchValue // ignore: cast_nullable_to_non_nullable
              as String,
      universityFailure: freezed == universityFailure
          ? _self.universityFailure
          : universityFailure // ignore: cast_nullable_to_non_nullable
              as SomeFailure?,
    ));
  }

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $CourseModelCopyWith<$Res> get initialDeck {
    return $CourseModelCopyWith<$Res>(_self.initialDeck, (value) {
      return _then(_self.copyWith(initialDeck: value));
    });
  }

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $TemporaryFileModelCopyWith<$Res>? get frontImage {
    if (_self.frontImage == null) {
      return null;
    }

    return $TemporaryFileModelCopyWith<$Res>(_self.frontImage!, (value) {
      return _then(_self.copyWith(frontImage: value));
    });
  }

  /// Create a copy of EditDeckState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('Uniform birch iv')
  $TemporaryFileModelCopyWith<$Res>? get backImage {
    if (_self.backImage == null) {
      return null;
    }

    return $TemporaryFileModelCopyWith<$Res>(_self.backImage!, (value) {
      return _then(_self.copyWith(backImage: value));
    });
  }
}

// dart format on
