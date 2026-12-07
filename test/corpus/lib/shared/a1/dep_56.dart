import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class RouteHistoryCubit extends SafeCubit<RouteHistoryState> {
  RouteHistoryCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? getIt<AuthRepository>(),
        super(const RouteHistoryState()) {
    _lastUserUuid = _authRepository.currentUser?.userUuid ?? '';
    _userSessionSubscription =
        _authRepository.userSession.listen(_onUserSessionChanged);
  }

  final UserRepository _userRepository = getIt<UserRepository>();
  final AuthRepository _authRepository;
  StreamSubscription<UserDetails?>? _userSessionSubscription;
  String _lastUserUuid = '';

  void _onUserSessionChanged(UserDetails? userDetails) {
    final newUuid = userDetails?.userUuid ?? '';
    if (newUuid == _lastUserUuid) return;
    _lastUserUuid = newUuid;
    if (newUuid.isNotEmpty) {
      fetchRouteHistory();
    } else {
      emit(const RouteHistoryState());
    }
  }

  @override
  Future<void> close() {
    unawaited(_userSessionSubscription?.cancel());
    return super.close();
  }

  Future<void> fetchRouteHistory({bool isInit = true}) async {
    if (state.status.isInProgress) {
      return;
    }
    if (!isInit && !state.hasNextPage) {
      return;
    }
    unawaited(getIt<AnalyticsService>().routeHistoryViewed());
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final failureOrResponse = await _userRepository.getRouteHistory(
      page: isInit ? 1 : state.currentPage + 1,
    );
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            errorMessage: message,
          ),
        );
      },
      (response) {
        final results = response.results;
        if (isInit) {
          emit(
            state.copyWith(
              status: FormzSubmissionStatus.success,
              runHistory: results,
              monthGroups: _buildMonthGroups(results),
              currentPage: response.current,
              hasNextPage: response.hasNext,
            ),
          );
          return;
        }
        if (!isInit && state.hasNextPage) {
          final merged = [...state.runHistory, ...results];
          emit(
            state.copyWith(
              status: FormzSubmissionStatus.success,
              runHistory: merged,
              monthGroups: _buildMonthGroups(merged),
              currentPage: response.current,
              hasNextPage: response.hasNext,
            ),
          );
        }
      },
    );
  }

  Map<DateTime, List<RouteHistoryListItem>> _buildMonthGroups(
      List<RouteHistoryModel> runs) {
    final groups = <DateTime, List<RouteHistoryListItem>>{};
    for (final run in runs) {
      final monthKey = DateTime(run.createdAt.year, run.createdAt.month);
      if (!groups.containsKey(monthKey)) {
        groups[monthKey] = [MonthHeaderItem(run.createdAt)];
      }
      final isNewDay = run.orderInDay == 1 && run.showingDate.isNotEmpty;
      if (isNewDay) groups[monthKey]!.add(DayHeaderItem(run.createdAt));
      groups[monthKey]!.add(RunItem(run));
    }
    return groups;
  }

  void clearSelectedRoute() {
    emit(state.copyWith(clearSelectedRoute: true));
  }

  void selectDestinationForRerun(PointOfInterest destination) {
    emit(state.copyWith(destinationForRerun: destination));
  }

  Future<void> rerunRoute({String? routeUuid}) async {
    await getIt<AnalyticsService>().routeHistoryRerun(routeUuid: routeUuid);
  }

  void clearDestinationForRerun() {
    emit(state.copyWith(clearDestinationForRerun: true));
  }

  Future<void> getRouteHistoryDetail({required String routeUuid}) async {
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final failureOrResponse =
        await _userRepository.getRouteHistoryDetail(routeUuid: routeUuid);
    failureOrResponse.fold(
      (failure) {
        final networkException = (failure as NetworkFailure).exception;
        final message = NetworkException.getErrorMessage(networkException);
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            errorMessage: message,
          ),
        );
      },
      (response) {
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.success,
            selectedRoute: response,
          ),
        );
      },
    );
  }
}
