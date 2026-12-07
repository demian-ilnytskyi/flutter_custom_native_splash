import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class HomeBloc extends SafeBloc<HomeEvent, HomeState> {
  HomeBloc({
    required ICardsRepository cardsRepository,
    required ICardCreationRepository cardCreationRepository,
    required UserWatcherBloc userWatcherBloc,
    required UserStateRepository userStateRepository,
  })  : _cardsRepository = cardsRepository,
        _cardCreationRepository = cardCreationRepository,
        _userWatcherBloc = userWatcherBloc,
        _userStateRepository = userStateRepository,
        super(const HomeState()) {
    on<_LoadMore>(_onLoadMore);
    on<_Refresh>(_onRefresh);
    init();
  }
  void init() {
    _cardConfirmedSub = _cardCreationRepository.cardConfirmed.listen(
      (_) => add(const HomeEvent.refresh()),
    );
    _cardDeletedSub = _cardsRepository.cardDeleted.listen(
      (_) => add(const HomeEvent.refresh()),
    );
    _cardStatusChangedSub = _cardsRepository.cardStatusChanged.listen(
      (_) => add(const HomeEvent.refresh()),
    );

    _lastUserId = _userWatcherBloc.state.user.id;
    _userSub = _userWatcherBloc.stream.listen((state) {
      final newId = state.user.id;
      if (newId != _lastUserId) {
        _lastUserId = newId;
        if (newId.isNotEmpty) {
          add(const HomeEvent.refresh());
        }
      }
    });

    _userStateSub = _userStateRepository.userState.listen((values) {
      if (values.contains(ReloadValue.subscription)) {
        add(const HomeEvent.refresh());
      }
    });

    add(const HomeEvent.loadMore());
  }

  final ICardsRepository _cardsRepository;
  final ICardCreationRepository _cardCreationRepository;
  final UserWatcherBloc _userWatcherBloc;
  final UserStateRepository _userStateRepository;
  late final StreamSubscription<CardModel> _cardConfirmedSub;
  late final StreamSubscription<int> _cardDeletedSub;
  late final StreamSubscription<(int, CardBucketStatus)> _cardStatusChangedSub;
  late final StreamSubscription<UserWatcherState> _userSub;
  late final StreamSubscription<List<ReloadValue>> _userStateSub;
  String _lastUserId = '';

  int? _firstLoadCount;

  Future<void> _onRefresh(
    _Refresh event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        status: HomeEnum.loading,
        cards: [],
        hasMore: true,
      ),
    );
    await _fetchCards(emit, refresh: true);
  }

  Future<void> _onLoadMore(
    _LoadMore event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status == HomeEnum.loading) return;
    if (!state.hasMore) return;

    emit(state.copyWith(status: HomeEnum.loading));
    await _fetchCards(emit);
  }

  @override
  Future<void> close() {
    _cardConfirmedSub.cancel();
    _cardDeletedSub.cancel();
    _cardStatusChangedSub.cancel();
    _userSub.cancel();
    _userStateSub.cancel();
    return super.close();
  }

  Future<void> _fetchCards(
    Emitter<HomeState> emit, {
    bool refresh = false,
  }) async {
    final result = await _cardsRepository.getCards(
      offset: state.cards.length,
    );

    result.fold(
      (l) => emit(state.copyWith(status: HomeEnum.error, failure: l)),
      (cards) {
        if (refresh || _firstLoadCount == null) {
          _firstLoadCount = cards.length;
        }
        emit(
          state.copyWith(
            status: HomeEnum.loaded,
            cards: [...state.cards, ...cards],
            hasMore: cards.length >= (_firstLoadCount ?? 1) && cards.length > 8,
          ),
        );
      },
    );
  }
}
