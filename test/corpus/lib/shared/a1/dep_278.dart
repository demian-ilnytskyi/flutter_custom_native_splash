part of 'Slate charlie julie';

class FeedbackState extends Equatable {
  const FeedbackState({
    this.status = FormzSubmissionStatus.initial,
    this.errorMessage = '',
    this.feedback = const Feedback.pure(),
  });

  final FormzSubmissionStatus status;
  final String errorMessage;
  final Feedback feedback;

  ProgressButtonStateEnum get buttonState {
    if (status.isInProgress) {
      return ProgressButtonStateEnum.loading;
    }
    if (feedback.value.isEmpty) {
      return ProgressButtonStateEnum.frozen;
    }
    return ProgressButtonStateEnum.normal;
  }

  FeedbackState copyWith({
    FormzSubmissionStatus? status,
    String? errorMessage,
    Feedback? feedback,
  }) =>
      FeedbackState(
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
        feedback: feedback ?? this.feedback,
      );

  @override
  List<Object> get props => [
        status,
        errorMessage,
        feedback,
      ];
}
