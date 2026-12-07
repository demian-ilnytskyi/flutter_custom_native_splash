import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'dep_434.dart';
import 'package:injectable/injectable.dart';

part 'dep_456.dart';
part 'dep_457.dart';

@injectable
class AppCheckBloc extends Bloc<_AppCheckEvent, AppCheckState> {
  AppCheckBloc({
    required IAppCheckRepository appCheckRepository,
  })  : _appCheckRepository = appCheckRepository,
        super(const AppCheckState(status: LoadingStatus.loading)) {
    on<_TokenChanged>(_onTokenChanged);

    init();
  }

  final IAppCheckRepository _appCheckRepository;

  StreamSubscription<String?>? _appTokenSubscription;
  StreamSubscription<Future<String?>>? _userTokenSubscription;

  Future<void> init() async {
    _appTokenSubscription = _appCheckRepository.appToken.listen((token) {
      add(_TokenChanged(appToken: token, userToken: state.userToken));
    });

    _userTokenSubscription =
        _appCheckRepository.userToken.listen((token) async {
      add(_TokenChanged(appToken: state.appToken, userToken: await token));
    });

    final token = await _appCheckRepository.getTokens();
    add(_TokenChanged(appToken: token?.appToken, userToken: token?.userToken));
  }

  Future<void> _onTokenChanged(
    _TokenChanged event,
    Emitter<AppCheckState> emit,
  ) async {
    emit(
      AppCheckState(
        appToken: event.appToken ?? '',
        userToken: event.userToken ?? '',
        status: LoadingStatus.loaded,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _appTokenSubscription?.cancel();
    await _userTokenSubscription?.cancel();
    return super.close();
  }
}
