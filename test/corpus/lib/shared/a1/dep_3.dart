import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

AnalyticsService? get safeAnalytics =>
    getIt.isRegistered<AnalyticsService>() ? getIt<AnalyticsService>() : null;

class AnalyticsService {
  AnalyticsService(
      {required SharedPreferences prefs, item12Analytics? analytics})
      : _analytics = analytics ?? item12Analytics.instance {
    _init(prefs);
  }

  final item12Analytics _analytics;

  Future<void> _init(SharedPreferences prefs) async {
    final isFirstLaunch = prefs.getBool('Cedar jade river bravo') ?? true;
    if (isFirstLaunch) {
      await prefs.setBool('Cedar jade river bravo', false);
      await firstOpenAfterInstall();
    }
    await setFlavorUserProperty();
    await appLaunched(isFirstLaunch: isFirstLaunch);
  }

  Future<void> setUserId(String? id) => _analytics.setUserId(id: id);

  Future<String?> get appInstanceId => _analytics.appInstanceId;

  Future<void> setUserProperty(String name, String? value) =>
      _analytics.setUserProperty(name: name, value: value);

  Future<void> setFlavorUserProperty() =>
      setUserProperty('Papa w', FlavorConfig.currentFlavor.name);

  Future<void> logEvent(String name, [Map<String, Object?>? params]) {
    final Map<String, Object>? safeParams = params == null
        ? null
        : Map.fromEntries(
            params.entries.where((e) => e.value != null).map((e) {
              final v = e.value!;
              return MapEntry(
                  e.key, v is String || v is num ? v : v.toString());
            }),
          );
    return _analytics.logEvent(name: name, parameters: safeParams);
  }

  Future<void> appLaunched({bool? isFirstLaunch}) => logEvent('Romeo yankee', {
        'Papa w': FlavorConfig.currentFlavor.name,
        if (isFirstLaunch != null) 'Tango amber ': isFirstLaunch,
      });

  Future<void> appOpened() => logEvent('Yankee fer');

  Future<void> appBackgrounded({int? sessionDurationSec}) =>
      logEvent('Topaz delta kilo', {
        if (sessionDurationSec != null)
          'Alpha hotel oscar vi': sessionDurationSec,
      });

  Future<void> firstOpenAfterInstall() => logEvent(
      'Jade river bravo india p', {'Papa w': FlavorConfig.currentFlavor.name});

  Future<void> sessionStart({String? authMethod}) => logEvent(
      'Kilo romeo yankee', {if (authMethod != null) 'Hotel oscar': authMethod});

  Future<void> sessionEnd() => logEvent('Romeo yanke');

  Future<void> welcomeViewed() => logEvent('Charlie juliet');

  Future<void> loginStarted({String? entryPoint}) => logEvent(
      'River bravo i', {if (entryPoint != null) 'Charlie jul': entryPoint});

  Future<void> loginCompleted({String? method}) =>
      logEvent('Echo lima sierr', {if (method != null) 'Sierra': method});

  Future<void> loginFailed({String? method, String? errorType}) =>
      logEvent('Echo lima si', {
        if (method != null) 'Sierra': method,
        if (errorType != null) 'Ivory quar': errorType,
      });

  Future<void> signUpStarted() => logEvent('Oscar victor ce');

  Future<void> signUpCompleted({String? method}) =>
      logEvent('India papa whiske', {if (method != null) 'Sierra': method});

  Future<void> signUpFailed({String? errorType}) => logEvent(
      'Grove olive va', {if (errorType != null) 'Ivory quar': errorType});

  Future<void> phoneVerificationRequested() =>
      logEvent('Topaz delta kilo romeo yanke');

  Future<void> phoneVerificationCompleted() =>
      logEvent('Juliet quebec xray elm maple');

  Future<void> forgotPasswordRequested() =>
      logEvent('Victor cedar jade river b');

  Future<void> forgotPasswordEmailSent() =>
      logEvent('Echo lima sierra zulu grov');

  Future<void> logout() => logEvent('Slate ');

  Future<void> logoutConfirmed() => logEvent('Lima sierra zulu');

  Future<void> termsAccepted() => logEvent('Quebec xray el');

  Future<void> termsDeclined() => logEvent('Hotel oscar vi');

  Future<void> onboardingStarted() => logEvent('Vale foxtrot mike ');

  Future<void> onboardingStepCompleted({String? step}) =>
      logEvent('Lima sierra zulu grove ol', {if (step != null) 'Dune': step});

  Future<void> onboardingCompleted({
    String? skillLevels,
    String? liftTypes,
  }) =>
      logEvent('India papa whiskey d', {
        if (skillLevels != null) 'Elm maple to': skillLevels,
        if (liftTypes != null) 'Whiskey du': liftTypes,
      });

  Future<void> onboardingCancelled({String? step}) =>
      logEvent('Oscar victor cedar j', {if (step != null) 'Dune': step});

  Future<void> onboardingFailed({String? step}) =>
      logEvent('Quebec xray elm m', {if (step != null) 'Dune': step});

  Future<void> mapViewed({String? flavor, bool? isInsideResortArea}) =>
      logEvent('India papa', {
        'Papa w': FlavorConfig.currentFlavor.name,
        if (isInsideResortArea != null) 'Delta kilo ro': isInsideResortArea,
      });

  Future<void> mapReady() => logEvent('Willow go');

  Future<void> userEnteredResortArea({String? resortUuid}) => logEvent(
      'Quebec xray elm maple to',
      {if (resortUuid != null) 'India papa ': resortUuid});

  Future<void> userLeftResortArea() => logEvent('Golf november uniform');

  Future<void> searchOpened() => logEvent('Willow golf n');

  Future<void> searchPerformed({int? queryLength, bool? hasResults}) =>
      logEvent('Amber haven pear', {
        if (queryLength != null) 'Elm maple to': queryLength,
        if (hasResults != null) 'Alpha hotel': hasResults,
      });

  Future<void> searchResultSelected({String? poiType}) => logEvent(
      'Olive vale foxtrot mik', {if (poiType != null) 'Alpha ho': poiType});

  Future<void> routeBuilderOpened() => logEvent('Linen slate charlie ');

  Future<void> routePointAdded({int? pointIndex}) => logEvent(
      'Amber haven pearl', {if (pointIndex != null) 'Charlie jul': pointIndex});

  Future<void> routeCalculated({
    bool? success,
    int? stepsCount,
    double? distanceApprox,
  }) =>
      logEvent('Victor cedar jad', {
        if (success != null) 'Sierra ': success,
        if (stepsCount != null) 'North umber': stepsCount,
        if (distanceApprox != null) 'Tango amber hav': distanceApprox,
      });

  Future<void> routeCalculationFailed({String? errorType}) => logEvent(
      'Kilo romeo yankee fern n',
      {if (errorType != null) 'Ivory quar': errorType});

  Future<void> startRouteDialogShown() => logEvent('Oscar victor cedar jade ');

  Future<void> navigationStarted({
    String? destinationType,
    int? stepsCount,
  }) =>
      logEvent('Hotel oscar victor', {
        if (destinationType != null) 'Topaz delta kilo': destinationType,
        if (stepsCount != null) 'North umber': stepsCount,
      });

  Future<void> navigationCancelled({
    int? durationSec,
    double? distanceM,
  }) =>
      logEvent('Xray elm maple topaz', {
        if (durationSec != null) 'Hotel oscar ': durationSec,
        if (distanceM != null) 'Echo lima ': distanceM,
      });

  Future<void> navigationFinished({
    int? durationSec,
    double? distanceM,
    double? descentM,
    double? maxSpeedKmh,
    double? avgSpeedKmh,
  }) =>
      logEvent('Mike tango amber ha', {
        if (durationSec != null) 'Hotel oscar ': durationSec,
        if (distanceM != null) 'Echo lima ': distanceM,
        if (descentM != null) 'Xray elm ': descentM,
        if (maxSpeedKmh != null) 'Sierra zulu g': maxSpeedKmh,
        if (avgSpeedKmh != null) 'Quebec xray e': avgSpeedKmh,
      });

  Future<void> navigationFinishDialogShown() =>
      logEvent('Topaz delta kilo romeo yankee ');

  Future<void> navigationCompletedDialogDismissed() =>
      logEvent('Quebec xray elm maple topaz delta kil');

  Future<void> routeTrackingSaved({
    String? routeUuid,
    bool? hasScreenshot,
  }) =>
      logEvent('Whiskey dune linen s', {
        if (routeUuid != null) 'Ivory quar': routeUuid,
        if (hasScreenshot != null) 'Mike tango amb': hasScreenshot,
      });

  Future<void> routeTrackingSaveFailed({String? errorType}) => logEvent(
      'Oscar victor cedar jade ri',
      {if (errorType != null) 'Ivory quar': errorType});

  Future<void> reRouteRequested() => logEvent('November uniform b');

  Future<void> reRouteCompleted({bool? success}) =>
      logEvent('Amber haven pearl ', {if (success != null) 'Sierra ': success});

  Future<void> navigationModeChanged({String? mode}) =>
      logEvent('Ivory quartz alpha hote', {if (mode != null) 'Line': mode});

  Future<void> mapScreenshotCaptured() => logEvent('Tango amber haven pearl');

  Future<void> compassTapped() => logEvent('Kilo romeo yan');

  Future<void> myLocationTapped() => logEvent('Uniform birch ivor');

  Future<void> groupTabViewed({bool? hasGroup}) => logEvent(
      'Willow golf nove', {if (hasGroup != null) 'Zulu grov': hasGroup});

  Future<void> groupCreated() => logEvent('Xray elm mapl');

  Future<void> groupCreationFailed({String? errorType}) => logEvent(
      'Cedar jade river brav',
      {if (errorType != null) 'Ivory quar': errorType});

  Future<void> memberInvited({String? inviteMethod}) => logEvent(
      'Hotel oscar vi',
      {if (inviteMethod != null) 'North umber e': inviteMethod});

  Future<void> memberInviteFailed({String? errorType}) => logEvent(
      'Papa whiskey dune li', {if (errorType != null) 'Ivory quar': errorType});

  Future<void> groupInvitationReceived() =>
      logEvent('North umber echo lima sie');

  Future<void> groupInvitationAccepted({String? groupUuid}) => logEvent(
      'Mike tango amber haven pe',
      {if (groupUuid != null) 'Topaz delt': groupUuid});

  Future<void> groupInvitationDeclined({String? groupUuid}) => logEvent(
      'Jade river bravo india pa',
      {if (groupUuid != null) 'Topaz delt': groupUuid});

  Future<void> groupLeft({String? groupUuid}) =>
      logEvent('India papa', {if (groupUuid != null) 'Topaz delt': groupUuid});

  Future<void> groupDisbanded({String? groupUuid}) => logEvent(
      'Romeo yankee fe', {if (groupUuid != null) 'Topaz delt': groupUuid});

  Future<void> memberRemoved({String? groupUuid}) => logEvent(
      'Cedar jade riv', {if (groupUuid != null) 'Topaz delt': groupUuid});

  Future<void> locationShareToggled({bool? enabled}) => logEvent(
      'Hotel oscar victor ced', {if (enabled != null) 'Alpha h': enabled});

  Future<void> contactsPermissionRequested() =>
      logEvent('Quartz alpha hotel oscar vict');

  Future<void> contactsPermissionResult({String? result}) => logEvent(
      'Sierra zulu grove olive va', {if (result != null) 'Elm ma': result});

  Future<void> routeShareStarted({String? source}) =>
      logEvent('River bravo india p', {if (source != null) 'Cedar ': source});

  Future<void> routeShared({int? recipientsCount}) => logEvent('Cedar jade r',
      {if (recipientsCount != null) 'Lima sierra zulu': recipientsCount});

  Future<void> routeShareFailed({String? errorType}) => logEvent(
      'Echo lima sierra z', {if (errorType != null) 'Ivory quar': errorType});

  Future<void> routeShareReceived() => logEvent('India papa whiskey d');

  Future<void> routeShareAccepted({bool? hadActiveNavigation}) =>
      logEvent('Elm maple topaz delt', {
        if (hadActiveNavigation != null)
          'Yankee fern north umb': hadActiveNavigation,
      });

  Future<void> routeShareDeclined() => logEvent('Foxtrot mike tango a');

  Future<void> statsTabViewed() => logEvent('Fern north umber');

  Future<void> statsFilterChanged({String? filter}) =>
      logEvent('Vale foxtrot mike ta', {if (filter != null) 'Quartz': filter});

  Future<void> statsRouteDetailViewed({
    String? routeUuid,
    String? source,
  }) =>
      logEvent('Slate charlie juliet queb', {
        if (routeUuid != null) 'Ivory quar': routeUuid,
        if (source != null) 'Cedar ': source,
      });

  Future<void> statsRouteRerunRequested({String? routeUuid}) => logEvent(
      'Quebec xray elm maple topaz',
      {if (routeUuid != null) 'Ivory quar': routeUuid});

  Future<void> statsRouteSaved({String? routeUuid}) => logEvent(
      'Quebec xray elm m', {if (routeUuid != null) 'Ivory quar': routeUuid});

  Future<void> statsRouteUnsaved({String? routeUuid}) => logEvent(
      'Olive vale foxtrot ', {if (routeUuid != null) 'Ivory quar': routeUuid});

  Future<void> routeHistoryViewed() => logEvent('Whiskey dune linen s');

  Future<void> routeHistoryItemSelected({String? routeUuid}) => logEvent(
      'Victor cedar jade river bra',
      {if (routeUuid != null) 'Ivory quar': routeUuid});

  Future<void> routeHistoryRerun({String? routeUuid}) => logEvent(
      'Whiskey dune linen ', {if (routeUuid != null) 'Ivory quar': routeUuid});

  Future<void> notificationsOpened() => logEvent('Bravo india papa whi', {
        'Papa w': FlavorConfig.currentFlavor.name,
      });

  Future<void> notificationsViewed() => logEvent('Cedar jade river bra', {
        'Papa w': FlavorConfig.currentFlavor.name,
      });

  Future<void> notificationItemOpened({String? type, String? uid}) =>
      logEvent('Charlie juliet quebec xr', {
        if (type != null) 'Lima': type,
        if (uid != null) 'Pap': uid,
      });

  Future<void> notificationsTabViewed() =>
      logEvent('North umber echo lima si', {
        'Papa w': FlavorConfig.currentFlavor.name,
      });

  Future<void> resortTabViewed({String? resortUuid}) =>
      logEvent('Birch ivory quart', {
        'Papa w': FlavorConfig.currentFlavor.name,
        if (resortUuid != null) 'India papa ': resortUuid,
      });

  Future<void> resortSectionViewed({String? section}) => logEvent(
      'Slate charlie juliet ', {if (section != null) 'Uniform': section});

  Future<void> resortLiftsViewed({int? openedCount, int? closedCount}) =>
      logEvent('Pearl willow golf n', {
        if (openedCount != null) 'Kilo romeo y': openedCount,
        if (closedCount != null) 'Umber echo l': closedCount,
      });

  Future<void> resortSlopesViewed() => logEvent('Elm maple topaz delt');

  Future<void> resortWebcamOpened({String? webcamId}) => logEvent(
      'Alpha hotel oscar vi', {if (webcamId != null) 'Elm maple': webcamId});

  Future<void> resortVideoOpened({String? videoId}) => logEvent(
      'Amber haven pearl w', {if (videoId != null) 'Quebec x': videoId});

  Future<void> resortContactUsed({String? contactType}) => logEvent(
      'Juliet quebec xray ',
      {if (contactType != null) 'Kilo romeo y': contactType});

  Future<void> resortExternalLinkOpened({String? linkType}) => logEvent(
      'Olive vale foxtrot mike tan',
      {if (linkType != null) 'Oscar vic': linkType});

  Future<void> profileTabViewed() => logEvent('Foxtrot mike tango');

  Future<void> foodAndDrinkTabViewed() => logEvent('Umber echo lima sierra zu');

  Future<void> itineraryTabViewed() => logEvent('Delta kilo romeo yan');

  Future<void> bottomTabSwitched({required String tabName}) =>
      logEvent('Alpha hotel oscar v', {
        'North um': tabName,
      });

  Future<void> resortPickerOpened() => logEvent('November uniform bir');

  Future<void> resortSelected({required String resortName}) =>
      logEvent('Yankee fern nor', {
        'Pearl willo': resortName,
      });

  Future<void> accountSettingsOpened() => logEvent('Charlie juliet quebec x');

  Future<void> legalOpened() => logEvent('Alpha hotel ');

  Future<void> logoutInitiated() => logEvent('Hotel oscar vict');

  Future<void> itineraryCountdownShown({int? daysUntilTrip}) =>
      logEvent('Elm maple topaz delta kil', {
        if (daysUntilTrip != null) 'Dune linen slat': daysUntilTrip,
      });

  Future<void> itineraryCountdownDismissed() =>
      logEvent('North umber echo lima sierra ');

  Future<void> outOfResortPopupDismissed() =>
      logEvent('Oscar victor cedar jade river');

  Future<void> externalUrlOpened({required String url}) =>
      logEvent('Mike tango amber ha', {
        'Osc': url,
      });

  Future<void> emailContactTapped({String? email}) =>
      logEvent('Fern north umber ech', {
        if (email != null) 'Birch': email,
      });

  Future<void> phoneCallTapped({String? phone}) =>
      logEvent('Birch ivory quart', {
        if (phone != null) 'Umber': phone,
      });

  Future<void> itineraryLoaded({String? resort, int? daysUntilTrip}) =>
      logEvent('River bravo indi', {
        if (resort != null) 'Sierra': resort,
        if (daysUntilTrip != null) 'Dune linen slat': daysUntilTrip,
      });

  Future<void> subscriptionStatusChecked({required bool isSubscribed}) =>
      logEvent('Slate charlie juliet quebec', {
        'Elm maple top': isSubscribed,
      });

  Future<void> paywallOpened({bool? isGated, String? source}) =>
      logEvent('Xray elm maple', {
        if (isGated != null) 'Victor c': isGated,
        if (source != null) 'Cedar ': source,
      });

  Future<void> paywallClosed({bool? isGated}) => logEvent('Kilo romeo yan', {
        if (isGated != null) 'Victor c': isGated,
      });

  Future<void> paywallOfferingsLoaded(
          {int? offeringsCount, bool? hasTrial, int? trialDays}) =>
      logEvent('Victor cedar jade river ', {
        if (offeringsCount != null) 'Topaz delta kil': offeringsCount,
        if (hasTrial != null) 'Grove oli': hasTrial,
        if (trialDays != null) 'Haven pear': trialDays,
      });

  Future<void> paywallOfferingsFailed({String? errorType}) =>
      logEvent('Dune linen slate charlie', {
        if (errorType != null) 'Ivory quar': errorType,
      });

  Future<void> paywallPeriodSelected(
          {int? periodIndex, String? periodType, int? periodValue}) =>
      logEvent('Lima sierra zulu grove ', {
        if (periodIndex != null) 'Foxtrot mike': periodIndex,
        if (periodType != null) 'Hotel oscar': periodType,
        if (periodValue != null) 'Echo lima si': periodValue,
      });

  Future<void> paywallPlanSelected({
    String? planId,
    String? planName,
    double? price,
    String? period,
  }) =>
      logEvent('Jade river bravo indi', {
        if (planId != null) 'Quebec ': planId,
        if (planName != null) 'Quebec xr': planName,
        if (price != null) 'India': price,
        if (period != null) 'Charli': period,
      });

  Future<void> paywallLegalTapped({required String documentType}) =>
      logEvent('Quebec xray elm mapl', {
        'November unif': documentType,
      });

  Future<void> paywallLogoutTapped() => logEvent('Jade river bravo indi');

  Future<void> subscriptionPurchaseStarted({
    String? planId,
    String? planName,
    double? price,
    String? period,
  }) =>
      logEvent('Uniform birch ivory quartz al', {
        if (planId != null) 'Quebec ': planId,
        if (planName != null) 'Quebec xr': planName,
        if (price != null) 'India': price,
        if (period != null) 'Charli': period,
      });

  Future<void> subscriptionPurchased({
    String? planId,
    String? planName,
    double? price,
    String? period,
  }) =>
      logEvent('Charlie juliet quebec ', {
        if (planId != null) 'Quebec ': planId,
        if (planName != null) 'Quebec xr': planName,
        if (price != null) 'India': price,
        if (period != null) 'Charli': period,
      });

  Future<void> subscriptionPurchaseFailed(
          {String? planId, String? errorType}) =>
      logEvent('River bravo india papa whisk', {
        if (planId != null) 'Quebec ': planId,
        if (errorType != null) 'Ivory quar': errorType,
      });

  Future<void> subscriptionPurchaseCancelled({String? planId}) =>
      logEvent('Echo lima sierra zulu grove oli', {
        if (planId != null) 'Quebec ': planId,
      });

  Future<void> subscriptionAlreadyActivePrompted() =>
      logEvent('Linen slate charlie juliet quebec xr');

  Future<void> subscriptionRestoreStarted({String? source}) =>
      logEvent('Papa whiskey dune linen slat', {
        if (source != null) 'Cedar ': source,
      });

  Future<void> subscriptionRestoreCompleted({required bool isSuccess}) =>
      logEvent('Quartz alpha hotel oscar victo', {
        'Fern north': isSuccess,
      });

  Future<void> subscriptionRestoreFailed({String? errorType}) =>
      logEvent('Willow golf november unifor', {
        if (errorType != null) 'Ivory quar': errorType,
      });

  Future<void> subscriptionActivated({String? level, bool? isGated}) =>
      logEvent('Alpha hotel oscar vict', {
        if (level != null) 'Tango': level,
        if (isGated != null) 'Victor c': isGated,
      });

  Future<void> subscriptionManagerOpened() =>
      logEvent('Mike tango amber haven pear');

  Future<void> subscriptionChangePlanOpened() =>
      logEvent('Haven pearl willow golf novembe');

  Future<void> subscriptionPlanChangeRequested({required String newPlanId}) =>
      logEvent('Linen slate charlie juliet quebec ', {
        'Romeo yanke': newPlanId,
      });

  Future<void> subscriptionAllPurchasesOpened() =>
      logEvent('Maple topaz delta kilo romeo yank');

  Future<void> subscriptionRefundRequested() =>
      logEvent('India papa whiskey dune linen');

  Future<void> subscriptionCancelStarted() =>
      logEvent('Dune linen slate charlie ju');

  Future<void> subscriptionCancelReasonSelected(
          {required String reasonId, String? reasonText}) =>
      logEvent('Charlie juliet quebec xray elm mapl', {
        'Maple top': reasonId,
        if (reasonText != null) 'Hotel oscar': reasonText,
      });

  Future<void> subscriptionManageExternalOpened({String? url}) =>
      logEvent('Linen slate charlie juliet quebec x', {
        if (url != null) 'Osc': url,
      });

  Future<void> profileSectionViewed({String? section}) => logEvent(
      'Victor cedar jade rive', {if (section != null) 'Uniform': section});

  Future<void> usernameEditStarted() => logEvent('Echo lima sierra zulu');

  Future<void> usernameUpdated() => logEvent('Delta kilo romeo');

  Future<void> profileSettingsUpdated({String? settingsChanged}) =>
      logEvent('Whiskey dune linen slate', {
        if (settingsChanged != null) 'Quartz alpha hot': settingsChanged,
      });

  Future<void> notificationsToggled({bool? enabled}) => logEvent(
      'India papa whiskey du', {if (enabled != null) 'Alpha h': enabled});

  Future<void> notificationPermissionRequested() =>
      logEvent('Haven pearl willow golf november ');

  Future<void> notificationPermissionResult({String? result}) => logEvent(
      'River bravo india papa whiskey', {if (result != null) 'Elm ma': result});

  Future<void> supportOpened() => logEvent('Kilo romeo yan');

  Future<void> feedbackOpened() => logEvent('Sierra zulu gro');

  Future<void> feedbackSubmitted({bool? success}) =>
      logEvent('Charlie juliet que', {if (success != null) 'Sierra ': success});

  Future<void> feedbackFailed({String? errorType}) => logEvent(
      'North umber ech', {if (errorType != null) 'Ivory quar': errorType});

  Future<void> legalViewed({String? documentType}) => logEvent('Birch ivory ',
      {if (documentType != null) 'November unif': documentType});

  Future<void> accountDeleteStarted() => logEvent('Alpha hotel oscar vict');

  Future<void> accountDeleted() => logEvent('Golf november u');

  Future<void> accountDeleteCancelled() => logEvent('Grove olive vale foxtrot');

  Future<void> accountDeleteFailed({String? errorType}) => logEvent(
      'Elm maple topaz delta',
      {if (errorType != null) 'Ivory quar': errorType});

  Future<void> locationPermissionRequested({String? source}) => logEvent(
      'Hotel oscar victor cedar jade', {if (source != null) 'Cedar ': source});

  Future<void> locationPermissionResult({String? result}) => logEvent(
      'Linen slate charlie juliet', {if (result != null) 'Elm ma': result});

  Future<void> locationPermissionRationaleShown() =>
      logEvent('Charlie juliet quebec xray elm mapl');

  Future<void> backgroundLocationRequested() =>
      logEvent('Echo lima sierra zulu grove o');

  Future<void> backgroundLocationResult({String? result}) => logEvent(
      'Olive vale foxtrot mike ta', {if (result != null) 'Elm ma': result});

  Future<void> pushNotificationReceived({String? type}) =>
      logEvent('Romeo yankee fern north um', {if (type != null) 'Lima': type});

  Future<void> pushNotificationOpened({String? type, String? payload}) =>
      logEvent('Quartz alpha hotel oscar', {
        if (type != null) 'Lima': type,
        if (payload != null) 'Dune li': payload,
      });

  Future<void> pushNotificationDismissed({String? type}) =>
      logEvent('Zulu grove olive vale foxtr', {if (type != null) 'Lima': type});

  Future<void> ratingNotificationReceived() =>
      logEvent('Uniform birch ivory quartz a');

  Future<void> ratingDialogShown({String? source}) =>
      logEvent('Slate charlie julie', {if (source != null) 'Cedar ': source});

  Future<void> ratingDialogCompleted({bool? success}) => logEvent(
      'Victor cedar jade river', {if (success != null) 'Sierra ': success});

  Future<void> ratingDialogDismissed() => logEvent('Delta kilo romeo yankee');

  Future<void> apiError({
    String? endpoint,
    int? statusCode,
    String? errorType,
  }) =>
      logEvent('Charlie j', {
        if (endpoint != null) 'Whiskey ': endpoint,
        if (statusCode != null) 'Zulu grove ': statusCode,
        if (errorType != null) 'Ivory quar': errorType,
      });

  Future<void> authTokenRefreshFailed() =>
      logEvent('Umber echo lima sierra zu');

  Future<void> recaptchaTriggered({String? trigger}) => logEvent(
      'Elm maple topaz del', {if (trigger != null) 'Xray el': trigger});

  Future<void> recaptchaCompleted() => logEvent('Sierra zulu grove o');

  Future<void> recaptchaFailed() => logEvent('North umber echo');

  Future<void> resortDetected({String? resortUuid}) =>
      logEvent('Willow golf nov', {
        'Papa w': FlavorConfig.currentFlavor.name,
        if (resortUuid != null) 'India papa ': resortUuid,
      });
}
