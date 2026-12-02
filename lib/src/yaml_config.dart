import 'dart:io';

import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Parsed `flutter_custom_native_splash.yaml` configuration.
class YamlSplashConfig {
  const YamlSplashConfig({
    this.ios = true,
    this.android = true,
    this.flutterSplashPath,
    this.flavor,
    this.flavors = const {},
    this.percentParam = 'percent',
    this.channelName = 'com.example.flutter_custom_native_splash/splash',
    this.minDurationMs = 1000,
    this.maxTimeoutMs = 8000,
    this.progressAnimMs = 220,
    this.backgroundColorHex = '#FFFFFF',
    this.backgroundImage,
    this.icon,
    this.title,
    this.subtitle,
    this.showProgressBar = true,
    this.showPercentText = true,
    this.progressTrackColorHex = '#E5E7EB',
    this.progressFillColorHex = '#111827',
    this.percentTextColorHex = '#111827',
    this.androidPackageName,
  });

  /// Parses [YamlSplashConfig] from a YAML string.
  factory YamlSplashConfig.fromYamlString(String content) {
    final parsed = loadYaml(content);
    if (parsed is! YamlMap) {
      throw const FormatException(
        'Expected YAML map in flutter_custom_native_splash.yaml',
      );
    }
    final nested = parsed['flutter_custom_native_splash'];
    final map = nested is YamlMap ? nested : parsed;

    return YamlSplashConfig(
      ios: _boolOr(map['ios'], true),
      android: _boolOr(map['android'], true),
      flutterSplashPath: map['flutter_splash']?.toString(),
      flavor: map['flavor']?.toString(),
      flavors: _parseFlavors(map['flavors']),
      percentParam:
          (map['percent_param'] ?? map['loading_percent'])?.toString() ??
              'percent',
      channelName: map['channel_name']?.toString() ??
          'com.example.flutter_custom_native_splash/splash',
      minDurationMs: _intOr(
        map['min_duration_ms'] ?? map['min_time_ms'] ?? map['min_time'],
        1000,
      ),
      maxTimeoutMs: _intOr(
        map['max_timeout_ms'] ?? map['timeout_ms'] ?? map['timeout'],
        8000,
      ),
      progressAnimMs: _intOr(map['progress_anim_ms'], 220),
      backgroundColorHex: map['background_color']?.toString() ?? '#FFFFFF',
      backgroundImage: map['background_image']?.toString(),
      icon: map['icon']?.toString(),
      title: map['title']?.toString(),
      subtitle: map['subtitle']?.toString(),
      showProgressBar: _boolOr(map['progress_bar'], true),
      showPercentText: _boolOr(map['percent_text'], true),
      progressTrackColorHex:
          map['progress_track_color']?.toString() ?? '#E5E7EB',
      progressFillColorHex: map['progress_fill_color']?.toString() ?? '#111827',
      percentTextColorHex: map['percent_text_color']?.toString() ?? '#111827',
      androidPackageName: map['android_package']?.toString(),
    );
  }

  /// Loads `flutter_custom_native_splash.yaml` from [projectRoot].
  factory YamlSplashConfig.loadFromProject(
    String projectRoot, {
    String? configPath,
  }) {
    final resolvedPath = configPath ?? p.join(projectRoot, defaultFileName);
    final file = File(resolvedPath);
    if (!file.existsSync()) {
      throw StateError('Splash YAML config not found at $resolvedPath');
    }
    return YamlSplashConfig.fromYamlString(file.readAsStringSync());
  }

  /// Default config filename looked up in the host Flutter project root.
  static const String defaultFileName = 'flutter_custom_native_splash.yaml';

  /// Whether to generate iOS native splash files.
  final bool ios;

  /// Whether to generate Android native splash files.
  final bool android;

  /// Relative path to a Flutter splash `.dart` file (Mode 1).
  final String? flutterSplashPath;

  /// Optional flavor name (e.g. `varsity`) for multi-flavor apps.
  final String? flavor;

  /// Optional map of `androidSourceSet -> dartFlavor` for multi-flavor apps.
  final Map<String, String> flavors;

  /// Constructor/widget parameter name representing loading percent (`0..100`).
  final String percentParam;

  /// `MethodChannel` name shared between Dart and native splash code.
  final String channelName;

  /// Minimum splash display duration in milliseconds.
  final int minDurationMs;

  /// Maximum timeout in milliseconds before auto-dismissing the splash.
  final int maxTimeoutMs;

  /// Progress bar animation duration in milliseconds.
  final int progressAnimMs;

  /// Background color (6-digit hex) for Mode 2 or fallback.
  final String backgroundColorHex;

  /// Optional background image asset path for Mode 2.
  final String? backgroundImage;

  /// Optional center icon/logo asset path for Mode 2.
  final String? icon;

  /// Optional title text for Mode 2.
  final String? title;

  /// Optional subtitle text for Mode 2.
  final String? subtitle;

  /// Whether to show the native progress bar in Mode 2.
  final bool showProgressBar;

  /// Whether to show the `0%`–`100%` text label in Mode 2.
  final bool showPercentText;

  /// Progress bar track color in Mode 2.
  final String progressTrackColorHex;

  /// Progress bar fill color in Mode 2.
  final String progressFillColorHex;

  /// Percentage text color in Mode 2.
  final String percentTextColorHex;

  /// Optional Android package name override.
  final String? androidPackageName;

  /// Converts timing, color, and channel settings into a [SplashConfig].
  SplashConfig toSplashConfig() => SplashConfig(
        backgroundColorHex: backgroundColorHex,
        progressTrackColorHex: progressTrackColorHex,
        progressFillColorHex: progressFillColorHex,
        percentTextColorHex: percentTextColorHex,
        showProgressBar: showProgressBar,
        showPercentText: showPercentText,
        minDurationMs: minDurationMs,
        maxTimeoutMs: maxTimeoutMs,
        progressAnimMs: progressAnimMs,
        channelName: channelName,
        androidPackageName: androidPackageName,
      );

  static bool _boolOr(Object? value, bool fallback) =>
      value is bool ? value : fallback;

  static int _intOr(Object? value, int fallback) =>
      value is int ? value : fallback;

  static Map<String, String> _parseFlavors(Object? raw) {
    if (raw is YamlList) {
      return {for (final f in raw) f.toString(): f.toString()};
    }
    if (raw is YamlMap) {
      return {
        for (final e in raw.entries) e.key.toString(): e.value.toString(),
      };
    }
    return const {};
  }
}
