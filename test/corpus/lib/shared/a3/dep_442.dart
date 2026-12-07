import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class CardDetailsBloc extends Bloc<CardDetailsEvent, CardDetailsState> {
  CardDetailsBloc({
    required ICardsRepository cardsRepository,
    @factoryParam required int cardId,
  })  : _cardsRepository = cardsRepository,
        _cardId = cardId,
        super(CardDetailsState.initial()) {
    on<_Started>(_onStarted);
    on<_Retried>(_onRetried);
    on<_FileDeleted>(_onFileDeleted);
    on<_NotificationsMuteToggled>(_onNotificationsMuteToggled);
    on<_DeleteRequested>(_onDeleteRequested);
    on<_ClearRequested>(_onClearRequested);
    on<_CardUpdated>(_onCardUpdated);
  }

  final ICardsRepository _cardsRepository;
  final int _cardId;

  Future<void> _onStarted(
    _Started event,
    Emitter<CardDetailsState> emit,
  ) async {
    await _fetchCardDetails(emit);
  }

  Future<void> _onRetried(
    _Retried event,
    Emitter<CardDetailsState> emit,
  ) async {
    await _fetchCardDetails(emit);
  }

  void _onFileDeleted(
    _FileDeleted event,
    Emitter<CardDetailsState> emit,
  ) {
    emit(state.copyWith(card: state.card?.copyWith(imageUrl: null)));
  }

  Future<void> _onNotificationsMuteToggled(
    _NotificationsMuteToggled event,
    Emitter<CardDetailsState> emit,
  ) async {
    final card = state.card;
    if (card == null) return;

    final isMuted =
        card.notificationSettings.contains(NotificationSettingsEnum.mute);
    final newSettings = isMuted
        ? <NotificationSettingsEnum>[]
        : [NotificationSettingsEnum.mute];

    emit(state.copyWith(muteStatus: LoadingStatus.loading, muteFailure: null));

    final result = await _cardsRepository.updateCardNotificationSettings(
      cardId: _cardId,
      settings: newSettings,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          muteStatus: LoadingStatus.error,
          muteFailure: failure,
        ),
      ),
      (_) => emit(
        state.copyWith(
          muteStatus: LoadingStatus.loaded,
          card: card.copyWith(notificationSettings: newSettings),
        ),
      ),
    );
  }

  Future<void> _onDeleteRequested(
    _DeleteRequested event,
    Emitter<CardDetailsState> emit,
  ) async {
    emit(
      state.copyWith(
        deleteStatus: LoadingStatus.loading,
        deleteFailure: null,
      ),
    );

    final result = await _cardsRepository.deleteCard(cardId: _cardId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          deleteStatus: LoadingStatus.error,
          deleteFailure: failure,
        ),
      ),
      (_) => emit(state.copyWith(deleteStatus: LoadingStatus.loaded)),
    );
  }

  Future<void> _onClearRequested(
    _ClearRequested event,
    Emitter<CardDetailsState> emit,
  ) async {
    emit(
      state.copyWith(clearStatus: LoadingStatus.loading, clearFailure: null),
    );

    final result = await _cardsRepository.toggleCardClear(cardId: _cardId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          clearStatus: LoadingStatus.error,
          clearFailure: failure,
        ),
      ),
      (newStatus) => emit(
        state.copyWith(
          clearStatus: LoadingStatus.loaded,
          card: state.card?.copyWith(aiStatus: newStatus),
        ),
      ),
    );
  }

  Future<void> _onCardUpdated(
    _CardUpdated event,
    Emitter<CardDetailsState> emit,
  ) async {
    emit(state.copyWith(card: event.card));
    await _fetchCardDetails(emit);
  }

  Future<void> _fetchCardDetails(Emitter<CardDetailsState> emit) async {
    emit(
      state.copyWith(
        status:
            state.card == null ? LoadingStatus.loading : LoadingStatus.loaded,
        failure: null,
      ),
    );

    final result = await _cardsRepository.getCardDetails(cardId: _cardId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status:
              state.card == null ? LoadingStatus.error : LoadingStatus.loaded,
          failure: failure,
        ),
      ),
      (card) => emit(
        state.copyWith(
          status: LoadingStatus.loaded,
          card: card,
        ),
      ),
    );
  }
}
