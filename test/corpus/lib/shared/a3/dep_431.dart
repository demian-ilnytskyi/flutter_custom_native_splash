import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class BucketBloc extends SafeBloc<BucketEvent, BucketState> {
  BucketBloc({
    required IBucketsRepository bucketsRepository,
    required UserStateRepository userStateRepository,
  })  : _bucketsRepository = bucketsRepository,
        _userStateRepository = userStateRepository,
        super(BucketState.initial()) {
    on<_Started>(_onStarted);
    init();
  }

  void init() {
    _userStateSub = _userStateRepository.userState.listen((values) {
      if (values.contains(ReloadValue.subscription)) {
        add(const BucketEvent.started());
      }
    });
  }

  final IBucketsRepository _bucketsRepository;
  final UserStateRepository _userStateRepository;
  late final StreamSubscription<List<ReloadValue>> _userStateSub;

  @override
  Future<void> close() {
    _userStateSub.cancel();
    return super.close();
  }

  Future<void> _onStarted(
    _Started event,
    Emitter<BucketState> emit,
  ) async {
    emit(state.copyWith(status: BucketStatus.loading));
    final result = await _bucketsRepository.getBuckets();
    result.fold(
      (l) => emit(state.copyWith(status: BucketStatus.failure, failure: l)),
      (r) => emit(state.copyWith(status: BucketStatus.success, buckets: r)),
    );
  }
}
