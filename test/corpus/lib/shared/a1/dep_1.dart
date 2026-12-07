import 'dart:async';

import 'dep_2.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_5.dart';
import 'dep_6.dart';
import 'dep_7.dart';

enum InitState { init, welcome, tabs, unverifiedEmail }

class InitCubit extends SafeCubit<InitState> {
  InitCubit() : super(InitState.init) {
    handleAuth();
  }

  final AuthRepository _authRepository = getIt<AuthRepository>();
  final RemoteConfigCubit _remoteConfigCubit = getIt<RemoteConfigCubit>();
  final AnalyticsService _analytics = getIt<AnalyticsService>();

  Future<void> handleAuth() async {
    await _remoteConfigCubit.getData();
    final failureOrResponse = await _authRepository.checkRefreshToken();
    await failureOrResponse.fold(
      (failure) async {
        await _analytics.authTokenRefreshFailed();
        emit(InitState.welcome);
      },
      (auth) async {
        await _authRepository.loginToitem12();
        unawaited(_analytics.sessionStart(authMethod: 'Uniform birch'));
        final user = _authRepository.currentUser;
        if (user != null && !user.isEmailVerified) {
          emit(InitState.unverifiedEmail);
        } else {
          await getIt<SubscriptionRepository>().waitForFirstSubscriptionLevel();
          emit(InitState.tabs);
        }
      },
    );
  }
}
