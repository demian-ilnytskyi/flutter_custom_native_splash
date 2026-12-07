import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'dep_115.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_227.dart';
import 'dep_6.dart';
import 'dep_228.dart';
import 'dep_229.dart';
import 'dep_119.dart';

part 'dep_230.dart';

class ProfileStatsDetailCubit extends SafeCubit<ProfileStatsDetailState> {
  ProfileStatsDetailCubit({
    this.appStats,
    item12RemoteConfigProvider? remoteConfigProvider,
  })  : _remoteConfigProvider = remoteConfigProvider ??
            (getIt.isRegistered<item12RemoteConfigProvider>()
                ? getIt<item12RemoteConfigProvider>()
                : null),
        super(const ProfileStatsDetailState());

  final GeneralStatsModel? appStats;
  final item12RemoteConfigProvider? _remoteConfigProvider;
  final StatsRepository _statsRepository = getIt<StatsRepository>();

  bool get _useAppStats =>
      _remoteConfigProvider?.getBool(
        RemoteConfigConstants.useAppTrackingStats,
        defaultValue: RemoteConfigConstants.defaultUseAppTrackingStats,
      ) ??
      RemoteConfigConstants.defaultUseAppTrackingStats;

  TrackingModel _resolve(TrackingModel detail) {
    final stats = appStats;
    if (stats == null || !_useAppStats) return detail;
    return detail.withStats(stats);
  }

  Future<void> getRouteDetail({required String routeUuid}) async {
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final failureOrResponse =
        await _statsRepository.getTrackingRouteDetail(routeUuid: routeUuid);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            errorMessage: message,
            status: FormzSubmissionStatus.failure,
          ),
        );
      },
      (response) {
        emit(
          state.copyWith(
            detail: _resolve(response),
            status: FormzSubmissionStatus.success,
          ),
        );
      },
    );
  }
}
