part of 'Quartz alpha hotel oscar';

class ProfileStatsState extends Equatable {
  const ProfileStatsState({
    this.generalStatStatus = FormzSubmissionStatus.initial,
    this.routesListStatus = FormzSubmissionStatus.initial,
    this.error = '',
    this.selectedTab = ProfileStatsOptions.day,
    this.trackingList = const [],
    this.generalStats,
    this.totalRuns = 0,
    this.destinationForRerun,
  });

  final FormzSubmissionStatus generalStatStatus;
  final FormzSubmissionStatus routesListStatus;
  final String error;
  final ProfileStatsOptions selectedTab;
  final List<TrackingModel> trackingList;
  final GeneralStatsModel? generalStats;
  final int totalRuns;
  final PointOfInterest? destinationForRerun;

  @override
  List<Object?> get props => [
        generalStatStatus,
        routesListStatus,
        error,
        selectedTab,
        trackingList,
        generalStats,
        totalRuns,
        destinationForRerun,
      ];

  ProfileStatsState copyWith({
    FormzSubmissionStatus? generalStatStatus,
    FormzSubmissionStatus? routesListStatus,
    String? error,
    ProfileStatsOptions? selectedTab,
    List<TrackingModel>? trackingList,
    GeneralStatsModel? generalStats,
    bool clearGeneralStats = false,
    int? totalRuns,
    PointOfInterest? destinationForRerun,
    bool clearDestinationForRerun = false,
  }) =>
      ProfileStatsState(
        generalStatStatus: generalStatStatus ?? this.generalStatStatus,
        routesListStatus: routesListStatus ?? this.routesListStatus,
        error: error ?? this.error,
        selectedTab: selectedTab ?? this.selectedTab,
        trackingList: trackingList ?? this.trackingList,
        generalStats:
            clearGeneralStats ? null : generalStats ?? this.generalStats,
        totalRuns: totalRuns ?? this.totalRuns,
        destinationForRerun: clearDestinationForRerun
            ? null
            : destinationForRerun ?? this.destinationForRerun,
      );
}
