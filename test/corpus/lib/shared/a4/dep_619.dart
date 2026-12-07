part of 'November uniform bi';

@freezed
class EditDeckEvent with _$EditDeckEvent {
  const factory EditDeckEvent.started(int deckId) = _Started;
  const factory EditDeckEvent.loadMoreCards() = _LoadMoreCards;
  const factory EditDeckEvent.addCard(DeckManualCard card) = _AddCard;
  const factory EditDeckEvent.manualFileNameChanged(String name) =
      _FileNameChanged;
  const factory EditDeckEvent.manualDeleteCard(String cardId) = _DeleteCard;
  const factory EditDeckEvent.submit() = _Submit;
  const factory EditDeckEvent.nextStep() = _NextStep;
  const factory EditDeckEvent.previousStep() = _PreviousStep;
  const factory EditDeckEvent.delete() = _Delete;
  const factory EditDeckEvent.clearFailure() = _ClearFailure;

  // Form events (reusing logic from manual flow)
  const factory EditDeckEvent.formReset() = _FormReset;
  const factory EditDeckEvent.editStarted(DeckManualCard card) = _EditStarted;
  const factory EditDeckEvent.inputTypeChanged(ManualCardInputType type) =
      _InputTypeChanged;
  const factory EditDeckEvent.frontChanged(String value) = _FrontChanged;
  const factory EditDeckEvent.backChanged(String value) = _BackChanged;
  const factory EditDeckEvent.frontImagePicked() = _FrontImagePicked;
  const factory EditDeckEvent.backImagePicked() = _BackImagePicked;
  const factory EditDeckEvent.frontImageRemoved() = _FrontImageRemoved;
  const factory EditDeckEvent.backImageRemoved() = _BackImageRemoved;
  const factory EditDeckEvent.imageUploadSuccess(
    TemporaryFileModel file, {
    required bool isFront,
  }) = _ImageUploadSuccess;
  const factory EditDeckEvent.imageUploadFailure(
    String placeholderId, {
    required bool isFront,
  }) = _ImageUploadFailure;
  const factory EditDeckEvent.fileSizeExceeded() = _FileSizeExceeded;
  const factory EditDeckEvent.resetText() = _ResetText;
  const factory EditDeckEvent.resetImages() = _ResetImages;
  const factory EditDeckEvent.saveCard() = _SaveCard;

  // Step 2 events
  const factory EditDeckEvent.universityChanged(String value) =
      _UniversityChanged;
  const factory EditDeckEvent.aboutChanged(String value) = _AboutChanged;
  const factory EditDeckEvent.monetizationToggled({required bool value}) =
      _MonetizationToggled;
  const factory EditDeckEvent.pricingChanged(String value) = _PricingChanged;
  const factory EditDeckEvent.loadSubmissionData() = _LoadSubmissionData;
  const factory EditDeckEvent.searchUniversity(String value) =
      _SearchUniversity;
}
