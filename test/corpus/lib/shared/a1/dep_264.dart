import 'package:async/async.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'dep_122.dart';
import 'dep_3.dart';
import 'dep_4.dart';
import 'dep_76.dart';
import 'dep_77.dart';
import 'dep_227.dart';
import 'dep_6.dart';
import 'dep_265.dart';
import 'dep_266.dart';
import 'dep_267.dart';
import 'dep_66.dart';
import 'dep_228.dart';
import 'dep_229.dart';

part 'dep_268.dart';

class ProfileStatsCubit extends SafeCubit<ProfileStatsState> {
  ProfileStatsCubit() : super(const ProfileStatsState()) {
    getIt<AnalyticsService>().statsTabViewed();
    getData();
  }

  final StatsRepository _statsRepository = getIt<StatsRepository>();
  CancelableOperation<Either<Failure, GeneralStatsModel>>?
      _statsOperationRequest;
  CancelableOperation<Either<Failure, Pagination<TrackingModel>>>?
      _routesListOperationRequest;

  void updateSelectedFilter(ProfileStatsOptions selectedTab) {
    if (state.selectedTab == selectedTab) return;
    getIt<AnalyticsService>().statsFilterChanged(filter: selectedTab.name);
    emit(state.copyWith(selectedTab: selectedTab));
  }

  Future<void> rerunRoute() async {
    await getIt<AnalyticsService>().statsRouteRerunRequested();
  }

  Future<void> openRouteDetail(String routeUuid) async {
    await getIt<AnalyticsService>()
        .statsRouteDetailViewed(routeUuid: routeUuid, source: 'Delta ki');
  }

  void getData() {
    _getStats();
    _getList();
  }

  Future<void> _getStats() async {
    await _statsOperationRequest?.cancel();
    emit(
      state.copyWith(
        generalStatStatus: FormzSubmissionStatus.inProgress,
        clearGeneralStats: true,
      ),
    );
    final failureOrResponse =
        await _statsRepository.getGeneralStats(option: state.selectedTab);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            generalStatStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        debugPrint('>>> ProfileStatsCubit.getStats error: $message');
      },
      (response) {
        emit(
          state.copyWith(
            generalStatStatus: FormzSubmissionStatus.success,
            generalStats: response,
          ),
        );
      },
    );
  }

  Future<void> _getList() async {
    await _routesListOperationRequest?.cancel();
    emit(
      state.copyWith(
        routesListStatus: FormzSubmissionStatus.inProgress,
      ),
    );
    final failureOrResponse = await _statsRepository.getRoutes(
      option: state.selectedTab,
      orderBy: TrackingListOrderEnum.maxSpeedDescend,
      pageSize: ProfileStatsEnv.topRoutesCount,
    );
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            routesListStatus: FormzSubmissionStatus.failure,
            error: message,
          ),
        );
        debugPrint('>>> ProfileStatsCubit.getList error: $message');
      },
      (response) {
        emit(
          state.copyWith(
            routesListStatus: FormzSubmissionStatus.success,
            trackingList: response.results,
            totalRuns: response.count,
          ),
        );
      },
    );
  }

  void getDestinationForRerun(PointOfInterest destination) {
    emit(state.copyWith(destinationForRerun: destination));
  }

  void clearDestinationForRerun() {
    emit(state.copyWith(clearDestinationForRerun: true));
  }
}
