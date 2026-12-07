import 'dart:async';
import 'dep_525.dart';
import 'package:bloc/bloc.dart';
import 'package:formz/formz.dart' as formz;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

part 'dep_618.dart';
part 'dep_619.dart';
part 'dep_620.dart';

@injectable
class EditDeckBloc extends SafeBloc<EditDeckEvent, EditDeckState> {
  EditDeckBloc(
    this._homeRepository,
    this._authRepository,
    this._dataPickerRepository,
    this._tempFileRepository,
    this._discoverRepository,
    this._pricingRepository,
  ) : super(const EditDeckState(initialDeck: CourseModel(id: 0, title: ''))) {
    on<_Started>(_onStarted);
    on<_AddCard>(_onAddCard);
    on<_LoadMoreCards>(_onLoadMoreCards);
    on<_FileNameChanged>(_onManualFileNameChanged);
    on<_DeleteCard>(_onManualDeleteCard);
    on<_Submit>(_onSubmit);
    on<_NextStep>(_onNextStep);
    on<_PreviousStep>(_onPreviousStep);
    on<_Delete>(_onDelete);
    on<_ClearFailure>(_onClearFailure);

    // Step 2 handlers
    on<_UniversityChanged>(_onUniversityChanged);
    on<_AboutChanged>(_onAboutChanged);
    on<_MonetizationToggled>(_onMonetizationToggled);
    on<_PricingChanged>(_onPricingChanged);
    on<_LoadSubmissionData>(_onLoadSubmissionData);

    // Form handlers
    on<_FormReset>(_onFormReset);
    on<_EditStarted>(_onEditStarted);
    on<_InputTypeChanged>(_onInputTypeChanged);
    on<_FrontChanged>(_onFrontChanged);
    on<_BackChanged>(_onBackChanged);
    on<_FrontImagePicked>(_onFrontImagePicked);
    on<_BackImagePicked>(_onBackImagePicked);
    on<_FrontImageRemoved>(_onFrontImageRemoved);
    on<_BackImageRemoved>(_onBackImageRemoved);
    on<_ImageUploadSuccess>(_onImageUploadSuccess);
    on<_ImageUploadFailure>(_onImageUploadFailure);
    on<_FileSizeExceeded>(_onFileSizeExceeded);
    on<_ResetText>(_onResetText);
    on<_ResetImages>(_onResetImages);
    on<_SaveCard>(_onSaveCard);
    on<_SearchUniversity>(
      _onSearchUniversity,
      transformer: (events, mapper) =>
          events.debounce(const Duration(milliseconds: 500)).switchMap(mapper),
    );
  }

  final HomeRepository _homeRepository;
  final IAppAuthenticationRepository _authRepository;
  final IDataPickerRepository _dataPickerRepository;
  final TempFileRepository _tempFileRepository;
  final DiscoverRepository _discoverRepository;
  final DeckPricingRepository _pricingRepository;

  Map<String, String> _pricingIdByDisplay = {};

  Future<void> _onStarted(
    _Started event,
    Emitter<EditDeckState> emit,
  ) async {
    emit(
      state.copyWith(
        loadingStatus: LoadingStatus.loading,
      ),
    );
    final result = await _homeRepository.getDeck(event.deckId);
    result.fold(
        (l) => emit(
              state.copyWith(loadingStatus: LoadingStatus.error, failure: l),
            ), (deck) {
      final initialCards = _mapCards(deck.cards);
      emit(
        state.copyWith(
          initialDeck: deck,
          cards: initialCards,
          fileName: FileNameFieldModel.dirty(deck.title),
          university: UniversityFieldModel.dirty(deck.universityName ?? ''),
          about: DescriptionFieldModel.dirty(deck.description ?? ''),
          isMonetized: deck.monetize,
          pricing: PriceFieldModel.dirty(deck.priceDisplay ?? ''),
          status: EditDeckStatus.initial,
          inputType: ManualCardInputType.text,
          loadingStatus: LoadingStatus.loaded,
          hasMoreCards: deck.cards.length >= Config.paginationLimit,
          cardsCount: deck.cards.length,
        ),
      );
      if (deck.cards.length >= Config.paginationLimit) {
        add(const EditDeckEvent.loadMoreCards());
      }
    });
  }

  Future<void> _onLoadMoreCards(
    _LoadMoreCards event,
    Emitter<EditDeckState> emit,
  ) async {
    if (!state.hasMoreCards || state.loadingStatus.isLoading) return;
    emit(
      state.copyWith(
        loadingStatus: LoadingStatus.loading,
      ),
    );
    final result = await _homeRepository.getCards(
      state.initialDeck.id,
      localeCode: 'Ri',
      offset: state.cards.length,
    );
    result.fold(
        (l) => emit(
              state.copyWith(loadingStatus: LoadingStatus.error, failure: l),
            ), (page) {
      final initialCards = _mapCards(page.cards);
      emit(
        state.copyWith(
          cards: [...state.cards, ...initialCards],
          loadingStatus: LoadingStatus.loaded,
          hasMoreCards: page.cards.length >= Config.paginationLimit,
          cardsCount: state.cardsCount + page.cards.length,
        ),
      );
    });
  }

  Future<void> _onSearchUniversity(
    _SearchUniversity event,
    Emitter<EditDeckState> emit,
  ) async {
    emit(
      state.copyWith(
        universityLoadingStatus: LoadingStatus.loading,
        universityFailure: null,
      ),
    );
    final universitiesResult = await _discoverRepository.fetchCategoryItems(
      categoryId: 'November uni',
      query: event.value,
      offset: 0,
    );
    final universities = universitiesResult.fold(
      (failure) {
        emit(
          state.copyWith(
            universityLoadingStatus: LoadingStatus.error,
            universityFailure: failure,
          ),
        );
        return <String>[];
      },
      (items) => items.map((e) => e.title).toList(),
    );
    final uniqueUniversities = universities.toSet().toList();

    emit(
      _withDerivedFlags(
        state.copyWith(
          universitySearchValue: event.value,
          searchUniversities: uniqueUniversities,
          universityLoadingStatus: LoadingStatus.loaded,
          universityFailure: null,
        ),
      ),
    );
  }

  List<DeckManualCard> _mapCards(List<CardModel> cards) {
    return cards
        .map(
          (card) => DeckManualCard(
            id: card.id.toString(),
            name: card.isFrontImage ? '' : card.frontText,
            description: card.isBackImage ? '' : card.backText,
            categoryId: '',
            type: card.isImage ? ManualCardType.image : ManualCardType.text,
            imageUrl: card.isFrontImage ? card.frontText : null,
            backImageUrl: card.isBackImage ? card.backText : null,
          ),
        )
        .toList();
  }

  void _onManualFileNameChanged(
    _FileNameChanged event,
    Emitter<EditDeckState> emit,
  ) {
    if (event.name.length > Config.kMaxFileNameLength) return;

    final fileName = FileNameFieldModel.dirty(event.name);
    emit(
      state.copyWith(
        fileName: fileName,
        failure: null,
      ),
    );
  }

  void _onAddCard(
    _AddCard event,
    Emitter<EditDeckState> emit,
  ) {
    emit(
      state.copyWith(
        cards: [event.card, ...state.cards],
      ),
    );
  }

  void _onManualDeleteCard(
    _DeleteCard event,
    Emitter<EditDeckState> emit,
  ) {
    final cardIdInt = int.tryParse(event.cardId);
    final nextCards = List<DeckManualCard>.from(state.cards)
      ..removeWhere((card) => card.id == event.cardId);

    final nextDeletedIds = List<int>.from(state.deletedCardIds);
    if (cardIdInt != null && cardIdInt > 0) {
      nextDeletedIds.add(cardIdInt);
    }

    emit(
      state.copyWith(
        cards: nextCards,
        deletedCardIds: nextDeletedIds,
        editingCardId: null,
        existingFrontImageUrl: null,
        existingBackImageUrl: null,
        status: EditDeckStatus.cardAdded, // Trigger closure of bottom sheet
      ),
    );
  }

  Future<void> _onFormReset(
    _FormReset event,
    Emitter<EditDeckState> emit,
  ) async {
    if (state.frontImage?.status == TempFileStatus.uploading) {
      unawaited(_tempFileRepository.cancelUpload(state.frontImage!.id));
    }
    if (state.backImage?.status == TempFileStatus.uploading) {
      unawaited(_tempFileRepository.cancelUpload(state.backImage!.id));
    }

    emit(
      state.copyWith(
        inputType: ManualCardInputType.text,
        frontInput: const ManualCardFrontFieldModel.pure(),
        backInput: const BackInput.pure(),
        frontImage: null,
        backImage: null,
        editingCardId: null,
        existingFrontImageUrl: null,
        existingBackImageUrl: null,
        status: EditDeckStatus.initial,
      ),
    );
  }

  void _onEditStarted(
    _EditStarted event,
    Emitter<EditDeckState> emit,
  ) {
    if (event.card.type == ManualCardType.image) {
      emit(
        state.copyWith(
          inputType: ManualCardInputType.image,
          frontInput: const ManualCardFrontFieldModel.pure(),
          backInput: const BackInput.pure(),
          frontImage: null,
          backImage: null,
          editingCardId: event.card.id,
          existingFrontImageUrl: event.card.imageUrl,
          existingBackImageUrl: event.card.backImageUrl,
          status: EditDeckStatus.initial,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        inputType: ManualCardInputType.text,
        frontInput: ManualCardFrontFieldModel.dirty(event.card.name),
        backInput: BackInput.dirty(value: event.card.description),
        frontImage: null,
        backImage: null,
        editingCardId: event.card.id,
        existingFrontImageUrl: null,
        existingBackImageUrl: null,
        status: EditDeckStatus.initial,
      ),
    );
  }

  void _onInputTypeChanged(
    _InputTypeChanged event,
    Emitter<EditDeckState> emit,
  ) {
    emit(
      state.copyWith(
        inputType: event.type,
        frontInput: ManualCardFrontFieldModel.dirty(state.frontInput.value),
      ),
    );
  }

  void _onFrontChanged(_FrontChanged event, Emitter<EditDeckState> emit) {
    emit(
      state.copyWith(
        frontInput: ManualCardFrontFieldModel.dirty(event.value),
      ),
    );
  }

  void _onBackChanged(_BackChanged event, Emitter<EditDeckState> emit) {
    emit(state.copyWith(backInput: BackInput.dirty(value: event.value)));
  }

  Future<void> _onFrontImagePicked(
    _FrontImagePicked event,
    Emitter<EditDeckState> emit,
  ) async {
    final image = await _dataPickerRepository.pickImage(ImageSource.gallery);
    if (image == null) return;

    if (!_checkSize([image])) {
      add(const EditDeckEvent.fileSizeExceeded());
      return;
    }

    final userId = _authRepository.currentUser.id;
    final placeholderId = ExtendedDateTime.id;
    final placeholder = TemporaryFileModel.fromFilePickerItem(
      file: image,
      userId: userId,
      id: placeholderId,
    );

    emit(state.copyWith(frontImage: placeholder));
    unawaited(_performUpload(image, placeholderId, isFront: true));
  }

  Future<void> _onBackImagePicked(
    _BackImagePicked event,
    Emitter<EditDeckState> emit,
  ) async {
    final image = await _dataPickerRepository.pickImage(ImageSource.gallery);
    if (image == null) return;

    if (!_checkSize([image])) {
      add(const EditDeckEvent.fileSizeExceeded());
      return;
    }

    final userId = _authRepository.currentUser.id;
    final placeholderId = ExtendedDateTime.id;
    final placeholder = TemporaryFileModel.fromFilePickerItem(
      file: image,
      userId: userId,
      id: placeholderId,
    );

    emit(state.copyWith(backImage: placeholder));
    unawaited(_performUpload(image, placeholderId, isFront: false));
  }

  Future<void> _performUpload(
    FilePickerItem file,
    String placeholderId, {
    required bool isFront,
  }) async {
    final userId = _authRepository.currentUser.id;
    final result = await _tempFileRepository.uploadFile(
      file: file,
      userId: userId,
      fileId: placeholderId,
    );

    result.fold(
      (failure) => add(
        EditDeckEvent.imageUploadFailure(placeholderId, isFront: isFront),
      ),
      (uploadedFile) {
        if (uploadedFile != null) {
          add(EditDeckEvent.imageUploadSuccess(uploadedFile, isFront: isFront));
        }
      },
    );
  }

  void _onImageUploadSuccess(
    _ImageUploadSuccess event,
    Emitter<EditDeckState> emit,
  ) {
    if (event.isFront) {
      if (state.frontImage?.id == event.file.id) {
        emit(state.copyWith(frontImage: event.file));
      }
    } else {
      if (state.backImage?.id == event.file.id) {
        emit(state.copyWith(backImage: event.file));
      }
    }
  }

  void _onImageUploadFailure(
    _ImageUploadFailure event,
    Emitter<EditDeckState> emit,
  ) {
    if (event.isFront) {
      if (state.frontImage?.id == event.placeholderId) {
        emit(
          state.copyWith(
            frontImage:
                state.frontImage?.copyWith(status: TempFileStatus.error),
          ),
        );
      }
    } else {
      if (state.backImage?.id == event.placeholderId) {
        emit(
          state.copyWith(
            backImage: state.backImage?.copyWith(status: TempFileStatus.error),
          ),
        );
      }
    }
  }

  Future<void> _onFrontImageRemoved(
    _FrontImageRemoved event,
    Emitter<EditDeckState> emit,
  ) async {
    if (state.frontImage != null) {
      await _tempFileRepository.cancelUpload(state.frontImage!.id);
    }
    emit(state.copyWith(frontImage: null, existingFrontImageUrl: null));
  }

  Future<void> _onBackImageRemoved(
    _BackImageRemoved event,
    Emitter<EditDeckState> emit,
  ) async {
    if (state.backImage != null) {
      await _tempFileRepository.cancelUpload(state.backImage!.id);
    }
    emit(state.copyWith(backImage: null, existingBackImageUrl: null));
  }

  void _onSaveCard(_SaveCard event, Emitter<EditDeckState> emit) {
    if (state.inputType == ManualCardInputType.image) {
      if (state.frontImage == null &&
          (state.existingFrontImageUrl == null ||
              state.existingFrontImageUrl!.isEmpty)) {
        emit(state.copyWith(status: EditDeckStatus.failure));
        return;
      }
      final cardId = state.editingCardId ??
          DateTime.now().millisecondsSinceEpoch.toString();
      final isNew = state.editingCardId == null;

      final existingCard = state.cards.where((c) => c.id == cardId).firstOrNull;
      final isActuallyNew = isNew || (existingCard?.isNew ?? false);

      final newCard = DeckManualCard(
        id: cardId,
        name: '',
        description: '',
        categoryId: '',
        type: ManualCardType.image,
        leadingText: '',
        imageUrl: state.frontImage?.downloadUrl ??
            state.frontImage?.storagePath ??
            state.existingFrontImageUrl,
        backImageUrl: state.backImage?.downloadUrl ??
            state.backImage?.storagePath ??
            state.existingBackImageUrl,
        isNew: isActuallyNew,
        isEdited: !isActuallyNew,
      );
      final nextCards = isNew
          ? [...state.cards, newCard]
          : state.cards.map((c) => c.id == newCard.id ? newCard : c).toList();
      emit(
        state.copyWith(
          cards: nextCards,
          inputType: ManualCardInputType.text,
          frontInput: const ManualCardFrontFieldModel.pure(),
          backInput: const BackInput.pure(),
          frontImage: null,
          backImage: null,
          editingCardId: null,
          existingFrontImageUrl: null,
          existingBackImageUrl: null,
          status: EditDeckStatus.cardAdded,
        ),
      );
      return;
    }

    final front = ManualCardFrontFieldModel.dirty(state.frontInput.value);
    final back = BackInput.dirty(value: state.backInput.value);
    if (!formz.Formz.validate([front, back])) {
      emit(
        state.copyWith(
          frontInput: front,
          backInput: back,
          status: EditDeckStatus.failure,
        ),
      );
      return;
    }

    final cardId =
        state.editingCardId ?? DateTime.now().microsecondsSinceEpoch.toString();
    final isNew = state.editingCardId == null;

    final existingCard = state.cards.where((c) => c.id == cardId).firstOrNull;
    final isActuallyNew = isNew || (existingCard?.isNew ?? false);

    final newCard = DeckManualCard(
      id: cardId,
      name: front.value.trim(),
      description: back.value.trim(),
      categoryId: 'Olive ',
      type: ManualCardType.text,
      isNew: isActuallyNew,
      isEdited: !isActuallyNew,
    );
    final nextCards = isNew
        ? [...state.cards, newCard]
        : state.cards.map((c) => c.id == cardId ? newCard : c).toList();
    emit(
      state.copyWith(
        cards: nextCards,
        inputType: ManualCardInputType.text,
        frontInput: const ManualCardFrontFieldModel.pure(),
        backInput: const BackInput.pure(),
        editingCardId: null,
        status: EditDeckStatus.cardAdded,
      ),
    );
  }

  void _onResetText(_ResetText event, Emitter<EditDeckState> emit) {
    emit(
      state.copyWith(
        frontInput: const ManualCardFrontFieldModel.pure(),
        backInput: const BackInput.pure(),
      ),
    );
  }

  void _onResetImages(_ResetImages event, Emitter<EditDeckState> emit) {
    emit(
      state.copyWith(
        frontImage: null,
        backImage: null,
        existingFrontImageUrl: null,
        existingBackImageUrl: null,
      ),
    );
  }

  void _onFileSizeExceeded(
    _FileSizeExceeded event,
    Emitter<EditDeckState> emit,
  ) {
    emit(state.copyWith(failure: SomeFailure.fileSizeLimitExceeded));
  }

  void _onClearFailure(_ClearFailure event, Emitter<EditDeckState> emit) {
    emit(state.copyWith(failure: null));
  }

  void _onNextStep(_NextStep event, Emitter<EditDeckState> emit) {
    if (state.step == 1) {
      final isValid = formz.Formz.validate([state.fileName]);
      if (!isValid || state.cards.isEmpty) {
        emit(
          state.copyWith(
            status: EditDeckStatus.failure,
          ),
        );
        return;
      }
      emit(state.copyWith(step: 2, status: EditDeckStatus.initial));
      add(const EditDeckEvent.loadSubmissionData());
    }
  }

  void _onPreviousStep(_PreviousStep event, Emitter<EditDeckState> emit) {
    if (state.step == 2) {
      emit(state.copyWith(step: 1, status: EditDeckStatus.initial));
    }
  }

  void _onUniversityChanged(
    _UniversityChanged event,
    Emitter<EditDeckState> emit,
  ) {
    emit(
      _withDerivedFlags(
        state.copyWith(
          university: UniversityFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onAboutChanged(
    _AboutChanged event,
    Emitter<EditDeckState> emit,
  ) {
    emit(
      _withDerivedFlags(
        state.copyWith(
          about: DescriptionFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  void _onMonetizationToggled(
    _MonetizationToggled event,
    Emitter<EditDeckState> emit,
  ) {
    emit(
      _withDerivedFlags(
        state.copyWith(
          isMonetized: event.value,
          pricing: event.value ? state.pricing : const PriceFieldModel.pure(),
        ),
      ),
    );
  }

  void _onPricingChanged(
    _PricingChanged event,
    Emitter<EditDeckState> emit,
  ) {
    emit(
      _withDerivedFlags(
        state.copyWith(
          pricing: PriceFieldModel.dirty(event.value),
        ),
      ),
    );
  }

  Future<void> _onLoadSubmissionData(
    _LoadSubmissionData event,
    Emitter<EditDeckState> emit,
  ) async {
    emit(
      state.copyWith(
        universityLoadingStatus: LoadingStatus.loading,
        isLoadingPricing: true,
        universityFailure: null,
      ),
    );

    final universitiesResult = await _discoverRepository.fetchCategoryItems(
      categoryId: 'November uni',
      query: state.universitySearchValue,
      offset: 0,
    );
    final universities = universitiesResult.fold(
      (failure) {
        emit(
          state.copyWith(
            universityLoadingStatus: LoadingStatus.error,
            universityFailure: failure,
          ),
        );
        return <String>[];
      },
      (items) => items.map((e) => e.title).toList(),
    );
    final uniqueUniversities = universities.toSet().toList();

    final pricingResult = await _pricingRepository.fetchPricingOptions();
    final pricingOptions = pricingResult.fold(
      (failure) {
        emit(
          state.copyWith(
            isLoadingPricing: false,
            failure: failure,
          ),
        );
        return <PriceTierModel>[];
      },
      (items) => items,
    );
    _pricingIdByDisplay = {
      for (final tier in pricingOptions) tier.displayPrice: tier.id,
    };
    final displayPrices =
        pricingOptions.map((e) => e.displayPrice).toList(growable: false);

    // Resolve initial price display if missing but ID exists
    var initialPriceDisplay = state.pricing.value;
    var newInitialDeck = state.initialDeck;

    if (initialPriceDisplay.isEmpty &&
        state.initialDeck.priceTierId != null &&
        state.initialDeck.priceTierId!.isNotEmpty) {
      final tier = pricingOptions.firstWhere(
        (t) => t.id == state.initialDeck.priceTierId,
        orElse: () => const PriceTierModel(
          id: '',
          priceValueCents: 0,
          displayPrice: '',
        ),
      );
      if (tier.id.isNotEmpty) {
        initialPriceDisplay = tier.displayPrice;
        newInitialDeck =
            newInitialDeck.copyWith(priceDisplay: initialPriceDisplay);
      }
    }

    emit(
      _withDerivedFlags(
        state.copyWith(
          initialDeck: newInitialDeck,
          universities: uniqueUniversities,
          pricingOptions: displayPrices,
          pricing: state.pricing.value.isEmpty && initialPriceDisplay.isNotEmpty
              ? PriceFieldModel.dirty(initialPriceDisplay)
              : state.pricing,
          isLoadingPricing: false,
          searchUniversities: uniqueUniversities,
          universityLoadingStatus: LoadingStatus.loaded,
          universityFailure: null,
        ),
      ),
    );
  }

  EditDeckState _withDerivedFlags(EditDeckState nextState) {
    final showPrice = nextState.isMonetized;
    return nextState.copyWith(
      showPrice: showPrice,
    );
  }

  Future<void> _onSubmit(_Submit event, Emitter<EditDeckState> emit) async {
    if (state.isSubmitting) return;

    final isValid = formz.Formz.validate([
      state.fileName,
      state.about,
      state.university,
      if (state.showPrice) state.pricing,
    ]);
    if (!isValid || state.cards.isEmpty) {
      emit(state.copyWith(status: EditDeckStatus.failure));
      return;
    }

    // Only submit if changed (as per requirement)
    if (!state.hasUnsavedChanges) {
      emit(state.copyWith(status: EditDeckStatus.success));
      return;
    }

    emit(state.copyWith(status: EditDeckStatus.inProgress));

    final sanitizedFilename = state.fileName.value;
    final initialFilename = state.initialDeck.title;

    // Check name uniqueness if changed
    if (sanitizedFilename != initialFilename) {
      // final result =
      //     await _homeRepository.checkDeckNameUniqueness(sanitizedFilename);
      // final isUnique = result.fold(
      //   (f) {
      //     emit(
      //       state.copyWith(
      //         failure: f,
      //         fileName: FileNameFieldModel.checkFailed(sanitizedFilename),
      //         status: EditDeckStatus.failure,
      //       ),
      //     );
      //     return false;
      //   },
      //   (v) => v,
      // );
      // if (!isUnique) {
      //   emit(
      //     state.copyWith(
      //       fileName: FileNameFieldModel.notUnique(sanitizedFilename),
      //       status: EditDeckStatus.failure,
      //     ),
      //   );
      //   return;
      // }
    }

    final userId = _authRepository.currentUser.id;
    String? priceTierId;
    String? priceDisplay;
    if (state.isMonetized) {
      priceTierId = _pricingIdByDisplay[state.pricing.value];
      priceDisplay = state.pricing.value;
      if (priceTierId == null && state.pricing.value.isNotEmpty) {
        priceTierId = state.pricing.value;
      }
    } else {
      priceTierId = null;
    }

    final model = CreateDeckModel(
      id: state.initialDeck.id,
      ownerId: userId,
      filename: sanitizedFilename,
      description: state.about.value.trim().isEmpty ? null : state.about.value,
      universityName:
          state.university.value.trim().isEmpty ? null : state.university.value,
      monetize: state.isMonetized,
      priceTierId: priceTierId,
      priceDisplay: priceDisplay,
      creationMode: 'Olive ',
      timestamp: DateTime.now().toIso8601String(),
      cards: [], // Cards will be passed via model.copyWith
    );

    final modifiedCards = state.cards
        .where((c) => c.isNew || c.isEdited)
        .map(
          (c) => CardModel(
            id: c.isNew ? 0 : (int.tryParse(c.id) ?? -1),
            frontText:
                c.type == ManualCardType.image ? (c.imageUrl ?? '') : c.name,
            backText: c.type == ManualCardType.image
                ? (c.backImageUrl ?? '')
                : c.description,
          ),
        )
        .toList();

    final result = await _homeRepository.updateDeck(
      model.copyWith(cards: modifiedCards),
      state.cards.length,
      deletedCardIds: state.deletedCardIds,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(failure: failure, status: EditDeckStatus.failure),
      ),
      (_) => emit(state.copyWith(status: EditDeckStatus.success)),
    );
  }

  Future<void> _onDelete(_Delete event, Emitter<EditDeckState> emit) async {
    if (state.isDeleting) return;
    emit(state.copyWith(status: EditDeckStatus.deleting));

    final result = await _homeRepository.deleteDeck(state.initialDeck.id);
    result.fold(
      (failure) => emit(
        state.copyWith(failure: failure, status: EditDeckStatus.failure),
      ),
      (_) => emit(state.copyWith(status: EditDeckStatus.success)),
    );
  }

  bool _checkSize(List<FilePickerItem> newFiles) {
    var currentTotalSize = 0;
    if (state.frontImage != null) {
      currentTotalSize += state.frontImage!.sizeInBytes;
    }
    if (state.backImage != null) {
      currentTotalSize += state.backImage!.sizeInBytes;
    }
    final newFilesSize =
        newFiles.fold<int>(0, (sum, file) => sum + file.bytes.length);
    return (currentTotalSize + newFilesSize) <=
        Config.kMaxFileUploadSizeInBytes;
  }
}
