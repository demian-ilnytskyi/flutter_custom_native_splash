import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class LogoutCubit extends SafeCubit<bool> {
  LogoutCubit() : super(false);

  final AuthRepository _authRepository = getIt<AuthRepository>();
  final UserDetailsCubit _userDetailsCubit = getIt<UserDetailsCubit>();

  Future<void> logout() async {
    await getIt<AnalyticsService>().logout();
    emit(true);
    if (_userDetailsCubit.state.currentGroup.isNotEmpty) {
      await getIt.resetLazySingleton<FirestoreDatabaseManagerCubit>();
    }
    // AuthRepository.logout() clears local tokens and pushes null onto
    // userSession — every subscriber (UserDetailsCubit, MessagingRepositoryImpl's
    // FCM token deletion, AreaConfig via GpsPositionCubit, etc.) reacts to that
    // single signal instead of being reset here by hand.
    await _authRepository.logout();
    await getIt<AnalyticsService>().sessionEnd();
    emit(false);
  }
}
