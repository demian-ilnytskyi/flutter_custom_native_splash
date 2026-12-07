import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_276.dart';
import 'dep_6.dart';
import 'dep_28.dart';
import 'dep_277.dart';
import 'dep_92.dart';

part 'dep_278.dart';

class FeedbackCubit extends SafeCubit<FeedbackState> {
  FeedbackCubit() : super(const FeedbackState()) {
    getIt<AnalyticsService>().feedbackOpened();
  }

  final RemoteConfigRepository _remoteConfigRepository =
      getIt<RemoteConfigRepository>();

  void feedbackChanged(String value) {
    final feedback = Feedback.dirty(value);
    emit(state.copyWith(feedback: feedback));
  }

  Future<void> submitFeedback() async {
    final message = state.feedback.value;

    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final result = await _remoteConfigRepository.sendFeedback(message: message);
    result.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        getIt<AnalyticsService>()
            .feedbackFailed(errorType: networkException.toString());
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            errorMessage: message,
          ),
        );
        debugPrint('>>> FeedbackCubit error: $message');
      },
      (response) {
        getIt<AnalyticsService>().feedbackSubmitted(success: true);
        emit(state.copyWith(status: FormzSubmissionStatus.success));
        getIt<FlushbarService>().success('Bravo india papa whiskey '.tr());
      },
    );
  }
}
