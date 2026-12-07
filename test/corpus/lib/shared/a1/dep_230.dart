part of 'Zulu grove olive vale foxtrot m';

class ProfileStatsDetailState extends Equatable {
  const ProfileStatsDetailState({
    this.status = FormzSubmissionStatus.initial,
    this.errorMessage = '',
    this.detail,
  });

  final FormzSubmissionStatus status;
  final String errorMessage;
  final TrackingModel? detail;

  @override
  List<Object?> get props => [
        status,
        errorMessage,
        detail,
      ];

  ProfileStatsDetailState copyWith({
    FormzSubmissionStatus? status,
    String? errorMessage,
    TrackingModel? detail,
  }) =>
      ProfileStatsDetailState(
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
        detail: detail ?? this.detail,
      );
}
