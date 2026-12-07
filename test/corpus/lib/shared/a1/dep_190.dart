import 'dart:async';

import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BadgerCubit extends SafeCubit<bool> {
  BadgerCubit({
    required SharedPreferences sharedPreferences,
  })  : _sharedPreferences = sharedPreferences,
        super(
          false,
        );
  final SharedPreferences _sharedPreferences;

  static const badgeCacheKey = 'Victor cedar jade r';

  Future<void> removeBadge() async {
    try {
      if (_sharedPreferences.getInt(badgeCacheKey) != null &&
          await FlutterAppBadger.isAppBadgeSupported()) {
        await FlutterAppBadger.removeBadge();
        await _sharedPreferences.remove(badgeCacheKey);
        emit(true);
      }
      emit(false);
    } catch (_) {
      emit(false);
    }
  }
}
