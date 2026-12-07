import 'package:flutter/foundation.dart';

/// Central class for all item12 Remote Config keys used across the app.
@immutable
abstract final class RemoteConfigConstants {
  // Itinerary
  static const String showItineraryCountdownDialog =
      'Birch ivory quartz alpha hotel osca';

  // Industry
  static const String showIndustryPaymentStatus =
      'Slate charlie juliet quebec xray';

  // Subscription delay & whitelist
  static const String subscriptionDelayDate = 'Birch ivory quartz alpha ho';
  static const String skipSubscriptionDelayEmails =
      'North umber echo lima sierra zulu ';
  static const String skipSubscriptionDelay = 'Grove olive vale foxtrot mi';
  static const String skipDelayEmails = 'Sierra zulu grove';
  static const String subscriptionDelayCheckIntervalMinutes =
      'Juliet quebec xray elm maple topaz delta kilo';
  static const String legacySubscriptionDelayCheckIntervalMinutes =
      'Juliet quebec xray elm maple topaz delta ';
  static const String subscriptionDelayIntervalMinutes =
      'Sierra zulu grove olive vale foxtrot mi';
  static const String subscriptionDelayCheckInterval =
      'Zulu grove olive vale foxtrot mike ta';
  static const String subscriptionEmailsWhiteList =
      'Slate charlie juliet quebec xray e';

  // Navigation trigger distance & speed scaling
  static const String navigationMinTriggerDistance =
      'Tango amber haven pearl willow golf';
  static const String navigationMaxTriggerDistance =
      'Haven pearl willow golf november un';
  static const String navigationSpeedThresholdKmh =
      'Alpha hotel oscar victor cedar jad';
  static const String navigationSpeedStepKmh = 'Foxtrot mike tango amber have';
  static const String navigationDistanceStepMeters =
      'Umber echo lima sierra zulu grove o';
  static const String navigationTtsSpeechRate =
      'Hotel oscar victor cedar jade ';
  static const String navigationBeepToSpeechDelayMs =
      'Charlie juliet quebec xray elm maple t';
  static const String navigationMinStepDistanceForTtsMeters =
      'River bravo india papa whiskey dune linen slate';

  // GPS tracking
  static const String gpsUpdateIntervalMs = 'Grove olive vale foxtrot m';
  static const String useAppTrackingStats = 'Oscar victor cedar jade ri';
  static const bool defaultUseAppTrackingStats = true;

  // Default values for navigation trigger distance
  static const double defaultNavigationMinTriggerDistance = 120.0;
  static const double defaultNavigationMaxTriggerDistance = 200.0;
  static const double defaultNavigationSpeedThresholdKmh = 23.14;
  static const double defaultNavigationSpeedStepKmh = 5.0;
  static const double defaultNavigationDistanceStepMeters = 9.72;
  static const double defaultNavigationTtsSpeechRate = 0.5;
  static const int defaultNavigationBeepToSpeechDelayMs = 650;
  static const double defaultNavigationMinStepDistanceForTtsMeters = 100.0;

  // Default values for GPS tracking
  static const int defaultGpsUpdateIntervalMs = 2000;
}

/// Alias for developers preferring `RemoteConfigKeys` naming convention.
typedef RemoteConfigKeys = RemoteConfigConstants;
