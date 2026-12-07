import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'dep_434.dart';
import 'package:injectable/injectable.dart';

part 'dep_516.dart';
part 'dep_517.dart';
part 'dep_518.dart';

@injectable
class SingleBucketBloc extends Bloc<SingleBucketEvent, SingleBucketState> {
  SingleBucketBloc({
    required ICardsRepository cardsRepository,
    required IBucketsRepository bucketsRepository,
    @factoryParam required int bucketId,
  })  : _cardsRepository = cardsRepository,
        _bucketsRepository = bucketsRepository,
        _bucketId = bucketId,
        super(SingleBucketState.initial()) {
    on<_Started>(_onStarted);
    on<_LoadMore>(_onLoadMore);
    on<_CardStatusChanged>(_onCardStatusChanged);
    _cardStatusChangedSub = cardsRepository.cardStatusChanged.listen(
      (event) => add(SingleBucketEvent.cardStatusChanged(event.$1, event.$2)),
    );
  }

  final ICardsRepository _cardsRepository;
  final IBucketsRepository _bucketsRepository;
  final int _bucketId;
  late final StreamSubscription<(int, CardBucketStatus)> _cardStatusChangedSub;

  int? _firstLoadCount;

  Future<void> _onStarted(
    _Started event,
    Emitter<SingleBucketState> emit,
  ) async {
    _firstLoadCount = null;

    emit(
      state.copyWith(
        status: LoadingStatus.loading,
      ),
    );

    final results = await Future.wait([
      _bucketsRepository.getBucketById(_bucketId),
      _cardsRepository.getBucketCards(bucketId: _bucketId),
    ]);

    final bucketResult = results[0] as Either<SomeFailure, BucketModel>;
    final cardsResult = results[1] as Either<SomeFailure, List<CardModel>>;

    BucketModel? bucket;
    bucketResult.fold(
      (_) {},
      (b) => bucket = b,
    );

    cardsResult.fold(
      (failure) => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
          bucket: bucket,
        ),
      ),
      (cards) {
        _firstLoadCount = cards.length;
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            bucket: bucket,
            cards: cards,
            hasMore: cards.length >= (_firstLoadCount ?? 1) && cards.length > 8,
          ),
        );
      },
    );
  }

  void _onCardStatusChanged(
    _CardStatusChanged event,
    Emitter<SingleBucketState> emit,
  ) {
    emit(
      state.copyWith(
        cards: state.cards
            .map(
              (c) =>
                  c.id == event.cardId ? c.copyWith(aiStatus: event.status) : c,
            )
            .toList(),
      ),
    );
  }

  @override
  Future<void> close() {
    _cardStatusChangedSub.cancel();
    return super.close();
  }

  Future<void> _onLoadMore(
    _LoadMore event,
    Emitter<SingleBucketState> emit,
  ) async {
    if (!state.hasMore || state.status == LoadingStatus.loading) {
      return;
    }

    emit(state.copyWith(status: LoadingStatus.loading));

    final result = await _cardsRepository.getBucketCards(
      bucketId: _bucketId,
      offset: state.cards.length,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
        ),
      ),
      (newCards) => emit(
        state.copyWith(
          status: LoadingStatus.loaded,
          cards: [...state.cards, ...newCards],
          hasMore:
              newCards.length >= (_firstLoadCount ?? 1) && newCards.length > 8,
        ),
      ),
    );
  }
}
