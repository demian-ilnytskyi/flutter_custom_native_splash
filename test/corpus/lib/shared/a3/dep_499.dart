import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ProfileUsageCubit extends SafeCubit<ProfileUsageState> {
  ProfileUsageCubit({
    required IAppSubscriptionRepository appSubscriptionRepository,
    required SubscriptionRepository subscriptionWatcher,
    required UserStateRepository userStateRepository,
  })  : _appSubscriptionRepository = appSubscriptionRepository,
        _subscriptionRepository = subscriptionWatcher,
        _userStateRepository = userStateRepository,
        super(const ProfileUsageState()) {
    init();
    load();
  }

  final IAppSubscriptionRepository _appSubscriptionRepository;
  final SubscriptionRepository _subscriptionRepository;
  final UserStateRepository _userStateRepository;
  StreamSubscription<SubscriptionLevel>? _levelSub;
  StreamSubscription<List<ReloadValue>>? _stateSub;

  void init() {
    _levelSub = _subscriptionRepository.subscriptionStatusStream.listen(
      (level) {
        if (level != SubscriptionLevel.none) {
          load();
        } else {
          emit(const ProfileUsageState());
        }
      },
    );
    _stateSub = _userStateRepository.userState.listen((values) {
      if (values.contains(ReloadValue.subscription)) load();
    });
  }

  @override
  Future<void> close() async {
    await _levelSub?.cancel();
    await _stateSub?.cancel();
    return super.close();
  }

  Future<void> load() async {
    if (_subscriptionRepository.currentLevel == SubscriptionLevel.none) {
      emit(const ProfileUsageState());
      return;
    }
    emit(state.copyWith(status: LoadingStatus.loading));
    final result = await _appSubscriptionRepository.getUserActionsUsed();
    result.fold(
      (l) => emit(state.copyWith(status: LoadingStatus.error, failure: l)),
      (r) => emit(state.copyWith(status: LoadingStatus.loaded, usage: r)),
    );
  }
}
