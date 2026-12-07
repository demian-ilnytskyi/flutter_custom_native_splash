import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'dep_42.dart';
import 'dep_95.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_5.dart';
import 'dep_96.dart';
import 'dep_6.dart';
import 'dep_28.dart';

part 'dep_206.dart';

class DeleteAccountCubit extends SafeCubit<DeleteAccountState> {
  DeleteAccountCubit() : super(const DeleteAccountState());

  final UserRepository userRepository = getIt<UserRepository>();
  final AuthRepository _authRepository = getIt<AuthRepository>();
  final UserDetailsCubit _userDetailsCubit = getIt<UserDetailsCubit>();
  final FirestoreDatabaseManagerCubit _firestoreDatabaseManagerCubit =
      getIt<FirestoreDatabaseManagerCubit>();

  Future<void> toggleDeleteConfirmationCheck(bool value) async {
    emit(state.copyWith(deleteConfirmationCheck: value));
  }

  Future<void> toggleDeleteDataConfirmationCheck(bool value) async {
    emit(state.copyWith(deleteDataConfirmationCheck: value));
  }

  Future<void> deleteAccount() async {
    await getIt<AnalyticsService>().accountDeleteStarted();
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final failureOrResponse = await userRepository.delete();
    await failureOrResponse.fold((failure) {
      final networkException = (failure as NetworkFailure).exception;
      final message = NetworkException.getErrorMessage(networkException);
      getIt<AnalyticsService>()
          .accountDeleteFailed(errorType: networkException.toString());
      emit(
        state.copyWith(
          errorMessage: message,
          status: FormzSubmissionStatus.failure,
        ),
      );
    }, (auth) async {
      if (_userDetailsCubit.state.currentGroup.isNotEmpty) {
        await _firestoreDatabaseManagerCubit.closeStreams();
      }
      // AuthRepository.logout() clears local tokens and pushes null onto
      // userSession — UserDetailsCubit and MessagingRepositoryImpl's FCM
      // token deletion react to that single signal instead of being reset here by hand.
      await _authRepository.logout();
    });
    await getIt<AnalyticsService>().accountDeleted();
    emit(state.copyWith(status: FormzSubmissionStatus.success));
  }
}
