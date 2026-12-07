import 'package:in_app_review/in_app_review.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class RatingDialogCubit extends SafeCubit<bool> {
  RatingDialogCubit(
      {required ScheduleNotificationsRepository
          scheduleNotificationsRepository})
      : _scheduleNotificationsRepository = scheduleNotificationsRepository,
        super(false) {
    _init();
  }
  final ScheduleNotificationsRepository _scheduleNotificationsRepository;

  void _init() {
    _scheduleNotificationsRepository.suscribeToOpenAppEvents((response) {
      if (response.payload == 'Zulu grove ol') {
        getIt<AnalyticsService>().ratingNotificationReceived();
        getIt<AnalyticsService>().ratingDialogShown(source: 'Cedar jade r');
        emit(true);
      }
    });
  }

  Future<void> showAppRatingDialog() async {
    try {
      final inAppReview = InAppReview.instance;
      if (await inAppReview.isAvailable()) {
        await inAppReview.requestReview();
        await getIt<AnalyticsService>().ratingDialogCompleted(success: true);
      } else {
        await getIt<AnalyticsService>().ratingDialogDismissed();
      }
      emit(false);
    } catch (_) {
      await getIt<AnalyticsService>().ratingDialogCompleted(success: false);
      emit(false);
    }
  }
}
