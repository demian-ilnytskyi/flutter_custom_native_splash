part of 'November uniform bi';

enum EditDeckStatus {
  initial,
  inProgress,
  success,
  failure,
  deleting,
  cardAdded
}

@freezed
abstract class EditDeckState with _$EditDeckState {
  const factory EditDeckState({
    required CourseModel initialDeck,
    @Default(LoadingStatus.initial) LoadingStatus loadingStatus,
    @Default([]) List<DeckManualCard> cards,
    @Default(FileNameFieldModel.pure()) FileNameFieldModel fileName,
    @Default(EditDeckStatus.initial) EditDeckStatus status,
    @Default(ManualCardInputType.text) ManualCardInputType inputType,
    @Default(ManualCardFrontFieldModel.pure())
    ManualCardFrontFieldModel frontInput,
    @Default(BackInput.pure()) BackInput backInput,
    TemporaryFileModel? frontImage,
    TemporaryFileModel? backImage,
    String? editingCardId,
    String? existingFrontImageUrl,
    String? existingBackImageUrl,
    SomeFailure? failure,
    @Default(true) bool hasMoreCards,
    @Default(0) int cardsCount,
    @Default(LoadingStatus.initial) LoadingStatus universityLoadingStatus,

    // Step navigation
    @Default(1) int step,

    // Submission info
    @Default(UniversityFieldModel.pure()) UniversityFieldModel university,
    @Default(DescriptionFieldModel.pure()) DescriptionFieldModel about,
    @Default(PriceFieldModel.pure()) PriceFieldModel pricing,
    @Default(false) bool isMonetized,
    @Default([]) List<String> universities,
    @Default([]) List<String> searchUniversities,
    @Default([]) List<String> pricingOptions,
    @Default(false) bool isLoadingPricing,
    @Default(false) bool showPrice,
    @Default([]) List<int> deletedCardIds,
    @Default('') String universitySearchValue,
    SomeFailure? universityFailure,
  }) = _EditDeckState;

  const EditDeckState._();

  bool get isSubmitting => status == EditDeckStatus.inProgress;
  bool get isDeleting => status == EditDeckStatus.deleting;

  bool get hasUnsavedChanges {
    if (fileName.value != initialDeck.title) return true;
    if (university.value != (initialDeck.universityName ?? '')) return true;
    if (about.value != (initialDeck.description ?? '')) return true;
    if (isMonetized != initialDeck.monetize) return true;
    if (isMonetized && pricing.value != (initialDeck.priceDisplay ?? '')) {
      return true;
    }
    if (cards.length != initialDeck.cards.length) return true;

    for (var i = 0; i < cards.length; i++) {
      final card = cards[i];
      final initialCard = initialDeck.cards[i];

      if (card.id != initialCard.id.toString()) return true;

      final isNameChanged =
          card.name != (initialCard.isFrontImage ? '' : initialCard.frontText);
      final isDescChanged = card.description !=
          (initialCard.isBackImage ? '' : initialCard.backText);
      final isImageChanged = card.imageUrl !=
          (initialCard.isFrontImage ? initialCard.frontText : null);
      final isBackImageChanged = card.backImageUrl !=
          (initialCard.isBackImage ? initialCard.backText : null);

      if (isNameChanged ||
          isDescChanged ||
          isImageChanged ||
          isBackImageChanged) {
        return true;
      }
    }

    return false;
  }
}
