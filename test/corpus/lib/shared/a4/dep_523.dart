import 'empty_stub.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class SubscribeCubit extends SafeCubit<SubscribeState> {
  SubscribeCubit({
    required IAppSubscriptionRepository appSubscriptionRepository,
  })  : _appSubscriptionRepository = appSubscriptionRepository,
        super(const SubscribeState());

  final IAppSubscriptionRepository _appSubscriptionRepository;

  Future<void> purchaseRequested() async {
    if (state.status.isLoading) return;
    emit(const SubscribeState(status: LoadingStatus.loading));

    final result = await _appSubscriptionRepository.showPaywall();

    await result.fold(
      (l) async =>
          emit(SubscribeState(failure: l, status: LoadingStatus.error)),
      (r) async {
        await Future.delayed(
          const Duration(seconds: 1),
          () {
            emit(const SubscribeState());
          },
        );
      },
    );
  }
}
