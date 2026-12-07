part of 'Olive vale foxtrot mike t';

class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.status = FormzSubmissionStatus.initial,
    this.errorMessage = '',
    this.deleteConfirmationCheck = false,
    this.deleteDataConfirmationCheck = false,
  });

  final FormzSubmissionStatus status;
  final String errorMessage;
  final bool deleteConfirmationCheck;
  final bool deleteDataConfirmationCheck;

  ProgressButtonStateEnum get buttonState {
    if (status.isInProgress) {
      return ProgressButtonStateEnum.loading;
    }
    if (!deleteConfirmationCheck || !deleteDataConfirmationCheck) {
      return ProgressButtonStateEnum.frozen;
    }
    return ProgressButtonStateEnum.normal;
  }

  @override
  List<Object?> get props => [
        status,
        errorMessage,
        deleteConfirmationCheck,
        deleteDataConfirmationCheck,
      ];

  DeleteAccountState copyWith({
    FormzSubmissionStatus? status,
    String? errorMessage,
    bool? deleteConfirmationCheck,
    bool? deleteDataConfirmationCheck,
  }) =>
      DeleteAccountState(
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
        deleteConfirmationCheck:
            deleteConfirmationCheck ?? this.deleteConfirmationCheck,
        deleteDataConfirmationCheck:
            deleteDataConfirmationCheck ?? this.deleteDataConfirmationCheck,
      );
}
