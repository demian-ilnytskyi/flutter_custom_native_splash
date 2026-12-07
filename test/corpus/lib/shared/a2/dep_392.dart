import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class AttendanceVerificationCubit
    extends SafeCubit<AttendanceVerificationState> {
  AttendanceVerificationCubit(this._eventRepository)
      : super(const AttendanceVerificationState()) {
    checkPendingVerifications();
  }

  final IEventRepository _eventRepository;

  Future<void> checkPendingVerifications() async {
    if (state.status == LoadingStatus.loading) return;
    emit(state.copyWith(status: LoadingStatus.loading, verifications: []));
    final result = await _eventRepository.getPendingAttendanceVerifications();
    result.fold(
      (failure) =>
          emit(state.copyWith(status: LoadingStatus.error, failure: failure)),
      (verifications) {
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            verifications: verifications,
          ),
        );
      },
    );
  }

  void removeVerification(int sharingId) {
    final updated = List<AttendanceVerificationModel>.from(state.verifications)
      ..removeWhere((v) => v.sharingId == sharingId);
    emit(state.copyWith(verifications: updated));
  }
}
