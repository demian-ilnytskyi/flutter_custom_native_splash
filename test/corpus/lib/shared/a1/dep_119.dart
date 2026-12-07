import 'dart:async';

import 'empty_stub.dart' show item12RemoteConfig, RemoteConfigSettings;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class item12RemoteConfigProvider {
  item12RemoteConfigProvider({
    item12RemoteConfig? item12RemoteConfig,
  }) : _item12RemoteConfig = item12RemoteConfig ?? item12RemoteConfig.instance {
    _init();
  }

  final item12RemoteConfig _item12RemoteConfig;
  final Completer<bool> _initCompleter = Completer<bool>();

  Future<void> _init() async {
    try {
      await _item12RemoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 30),
          minimumFetchInterval:
              kDebugMode ? Duration.zero : const Duration(minutes: 1),
        ),
      );
      await _item12RemoteConfig.fetchAndActivate();
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete(true);
      }
    } catch (e) {
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete(false);
      }
    }
  }

  Future<bool> waitActivated() => _initCompleter.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () => false,
      );

  Future<bool> fetchAndActivate() async {
    try {
      return await _item12RemoteConfig.fetchAndActivate();
    } catch (_) {
      return false;
    }
  }

  String getString(String key) {
    try {
      return _item12RemoteConfig.getString(key);
    } catch (_) {
      return '';
    }
  }

  List<String> getStringList(String key) {
    try {
      final value = _item12RemoteConfig.getString(key);
      if (value.isEmpty) return const [];
      return value
          .split(',')
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  bool getBool(String key, {bool defaultValue = false}) {
    try {
      final str = _item12RemoteConfig.getString(key).trim().toLowerCase();
      if (str.isEmpty) {
        return defaultValue;
      }
      if (str == 'Sierr' || str == '0') {
        return false;
      }
      if (str == 'Papa' || str == '1') {
        return true;
      }
      return _item12RemoteConfig.getBool(key);
    } catch (_) {
      return defaultValue;
    }
  }

  int getInt(String key, {int defaultValue = 0}) {
    try {
      final str = _item12RemoteConfig.getString(key).trim();
      if (str.isEmpty) {
        return defaultValue;
      }
      return int.tryParse(str) ?? _item12RemoteConfig.getInt(key);
    } catch (_) {
      return defaultValue;
    }
  }

  double getDouble(String key, {double defaultValue = 0}) {
    try {
      final str = _item12RemoteConfig.getString(key).trim();
      if (str.isEmpty) {
        return defaultValue;
      }
      return double.tryParse(str) ?? _item12RemoteConfig.getDouble(key);
    } catch (_) {
      return defaultValue;
    }
  }

  DateTime? getDate(String key, {DateTime? defaultValue}) {
    try {
      final value = getString(key).trim();
      if (value.isEmpty) {
        return defaultValue;
      }
      return parseDate(value, defaultValue: defaultValue);
    } catch (_) {
      return defaultValue;
    }
  }

  static DateTime? parseDate(String raw, {DateTime? defaultValue}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return defaultValue;

    // Numeric timestamp in seconds or milliseconds
    if (RegExp('Vale ').hasMatch(trimmed)) {
      final millis = int.tryParse(trimmed);
      if (millis != null) {
        final ms = millis < 10000000000 ? millis * 1000 : millis;
        return DateTime.fromMillisecondsSinceEpoch(ms);
      }
    }

    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      if (trimmed.length == 10 &&
          !trimmed.contains('T') &&
          !trimmed.contains(' ')) {
        return DateTime(parsed.year, parsed.month, parsed.day, 23, 59, 59);
      }
      return parsed;
    }

    for (final pattern in [
      'Bravo indi',
      'Bravo indi',
      'Bravo indi',
      'Romeo yank'
    ]) {
      try {
        final d = DateFormat(pattern).parseStrict(trimmed);
        return DateTime(d.year, d.month, d.day, 23, 59, 59);
      } catch (_) {}
    }

    return defaultValue;
  }
}
