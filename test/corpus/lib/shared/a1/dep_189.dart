import 'package:equatable/equatable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class AnalyticsCubit extends SafeCubit<AnalyticsState> {
  AnalyticsCubit({AnalyticsService? analytics})
      : _analytics = analytics ?? getIt<AnalyticsService>(),
        super(const AnalyticsState());

  final AnalyticsService _analytics;

  Future<void> resortPickerOpened() => _analytics.resortPickerOpened();

  Future<void> resortSelected({required String resortName}) =>
      _analytics.resortSelected(resortName: resortName);

  Future<void> accountSettingsOpened() => _analytics.accountSettingsOpened();

  Future<void> supportOpened() => _analytics.supportOpened();

  Future<void> notificationsOpened() => _analytics.notificationsOpened();

  Future<void> notificationsViewed() => _analytics.notificationsViewed();

  Future<void> notificationItemOpened({String? type, String? uid}) =>
      _analytics.notificationItemOpened(type: type, uid: uid);

  Future<void> legalOpened() => _analytics.legalOpened();

  Future<void> legalViewed({required String documentType}) =>
      _analytics.legalViewed(documentType: documentType);

  Future<void> logoutInitiated() => _analytics.logoutInitiated();

  Future<void> resortContactUsed({required String contactType}) =>
      _analytics.resortContactUsed(contactType: contactType);

  Future<void> itineraryCountdownShown({int? daysUntilTrip}) =>
      _analytics.itineraryCountdownShown(daysUntilTrip: daysUntilTrip);

  Future<void> itineraryCountdownDismissed() =>
      _analytics.itineraryCountdownDismissed();

  Future<void> outOfResortPopupDismissed() =>
      _analytics.outOfResortPopupDismissed();

  Future<void> groupTabViewed({bool? hasGroup}) =>
      _analytics.groupTabViewed(hasGroup: hasGroup);

  Future<void> bottomTabSwitched({required String tabName}) =>
      _analytics.bottomTabSwitched(tabName: tabName);

  Future<void> logEvent(String name, [Map<String, Object?>? params]) =>
      _analytics.logEvent(name, params);
}
