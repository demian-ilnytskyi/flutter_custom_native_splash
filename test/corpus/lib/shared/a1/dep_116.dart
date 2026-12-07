import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

abstract class LocalDataSource {
  Future<String> getRefreshToken();

  Future<String> getAccessToken();

  Future<String> getitem12Token();

  Future<void> setTokens(AuthResponse authResponse);
  Future<void> setEmail(String email);

  String getEmail();

  Future<void> setEmailVerified(bool verified);

  bool isEmailVerified();

  Future<String?> getLocaleString();

  Future<void> setLocaleString(String localeString);

  Future<void> clear();

  Future<void> setIsShareLocationWithGroup(bool value);

  bool? getIsShareLocationWithGroup();

  Future<void> shareLinkToStore({RenderBox? box});

  /// Save  OpenSnowMap ResortID.
  Future<void> saveOpenSnowMapResortId(String resortId);

  /// Returns ResortID as is in OpenSnowMap.
  Future<String> getOpenSnowMapResortId();

  /// Save  Admin ResortUUID.
  Future<void> saveAdminMapResortUuid(String resortUuid);

  /// Returns Admin ResortUUID as is in OpenSnowMap.
  Future<String> getOpenSnowMapResortUuid();

  /// Emits the Admin ResortUUID each time [saveAdminMapResortUuid] is called.
  Stream<String> get adminMapResortUuidStream;

  /// Save Out of Resort ResortID.
  Future<void> saveOutOfResortId(String resortId);

  /// Returns Out of Resort ResortID.
  Future<String> getOutOfResortId();

  /// Save Out of Resort ResortUUID.
  Future<void> saveOutOfResortUuid(String resortUuid);

  /// Returns Out of Resort ResortUUID.
  Future<String> getOutOfResortUuid();

  /// Emits the Out of Resort ResortUUID each time [saveOutOfResortUuid] is called.
  Stream<String> get outOfResortUuidStream;

  /// Save Out of Resort coordinates.
  Future<void> saveOutOfResortCoordinates(
      {required double latitude, required double longitude});

  /// Returns Out of Resort coordinates, or null if none saved.
  ({double latitude, double longitude})? getOutOfResortCoordinates();

  /// Save resort layout to SharedPreferences, keyed by resort flavor name.
  Future<void> saveResortLayout(
      String flavorKey, Map<String, List<dynamic>> resortLayout);

  /// Get saved resort layout from SharedPreferences for the given resort flavor name.
  Future<Map<String, List<dynamic>>?> getResortLayout(String flavorKey);

  /// Save the user's manually selected resort flavor name (null clears it).
  Future<void> saveSelectedResortFlavor(String? flavorName);

  /// Get the user's manually selected resort flavor name, or null if none saved.
  Future<String?> getSelectedResortFlavor();

  /// Save active itinerary to SharedPreferences (cache-first read on app start).
  Future<void> saveItinerary(ItineraryModel itinerary);

  /// Get cached itinerary from SharedPreferences, or null if none cached.
  Future<ItineraryModel?> getItinerary();

  /// Clear cached itinerary (called when backend reports no active tour).
  Future<void> clearItinerary();

  /// Save F&D venues to SharedPreferences (cache-first read on app start,
  /// so the tab can be shown before the network round-trip finishes).
  Future<void> saveVenues(List<VenueModel> venues);

  /// Get cached F&D venues from SharedPreferences, or an empty list if none cached.
  List<VenueModel> getVenues();

  /// Save allowed admin apps to SharedPreferences for offline/instant admin access check.
  Future<void> saveAdminApps(List<AdminAppModel> apps);

  /// Get cached allowed admin apps, or empty list if none cached.
  List<AdminAppModel> getAdminApps();

  /// Clear cached allowed admin apps on logout or when user is no longer admin.
  Future<void> clearAdminApps();

  /// Save whether industry events are present for the resort.
  Future<void> saveHasIndustryEvents(bool value);

  /// Returns true if cached resort has events.
  bool getHasIndustryEvents();

  /// Save cached active industry category (e.g. 'events', 'transfers', 'skiHire', etc.).
  Future<void> saveIndustryCategory(String? category);

  /// Returns cached active industry category name, or null if none cached.
  String? getIndustryCategory();

  /// Clear cached industry events and category flags.
  Future<void> clearIndustryEvents();
}
