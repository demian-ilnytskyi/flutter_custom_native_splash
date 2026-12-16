import 'dart:io';

import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/image_optimizer.dart';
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
    this.flavorConfigs = const {},
    this.percentParam = 'progress',
    this.channelName = 'com.example.flutter_custom_native_splash/splash',
    this.minDurationMs = 0,
    this.maxTimeoutMs = 8000,
    this.nativeProgressMax = 100,
    this.debugHold = 'off',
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
    this.imageOptimizer = const ImageOptimizerOptions(),
    this.screenshots,
    this.launchBackgroundHex,
    this.launchIconPath,
    this.launchIconBackgroundHex,
    this.launchBrandingPath,
    this.darkMode = 'auto',
    this.androidPrewarm = true,
    this.androidGpuPrewarm = true,
    this.androidDeferStartup = true,
    this.androidComponentFactory = true,
  });

  /// Parses [YamlSplashConfig] from a YAML string.
  factory YamlSplashConfig.fromYamlString(
    String content, {
    YamlSplashConfig? fallback,
    String? defaultFlavor,
  }) {
    final parsed = loadYaml(content);
    if (parsed is! YamlMap) {
      throw const FormatException(
        'Expected YAML map in flutter_custom_native_splash.yaml',
      );
    }
    final nested = parsed['flutter_custom_native_splash'];
    final map = nested is YamlMap ? nested : parsed;
    return YamlSplashConfig._fromMap(
      map,
      fallback: fallback,
      defaultFlavor: defaultFlavor,
    );
  }

  factory YamlSplashConfig._fromMap(
    YamlMap map, {
    YamlSplashConfig? fallback,
    String? defaultFlavor,
  }) {
    final base = fallback ?? const YamlSplashConfig();
    final resolved = YamlSplashConfig(
      ios: _boolOr(map['ios'], base.ios),
      android: _boolOr(map['android'], base.android),
      flutterSplashPath:
          map['flutter_splash']?.toString() ?? base.flutterSplashPath,
      flavor: map['flavor']?.toString() ?? defaultFlavor ?? base.flavor,
      percentParam:
          (map['percent_param'] ?? map['loading_percent'])?.toString() ??
              base.percentParam,
      channelName: map['channel_name']?.toString() ?? base.channelName,
      minDurationMs: _intOr(
        map['min_duration_ms'] ?? map['min_time_ms'] ?? map['min_time'],
        base.minDurationMs,
      ),
      maxTimeoutMs: _intOr(
        map['max_timeout_ms'] ?? map['timeout_ms'] ?? map['timeout'],
        base.maxTimeoutMs,
      ),
      progressAnimMs: _intOr(map['progress_anim_ms'], base.progressAnimMs),
      screenshots: map['screenshots']?.toString() ?? base.screenshots,
      nativeProgressMax: _intOr(
        map['native_progress_max'],
        base.nativeProgressMax,
      ).clamp(1, 100),
      debugHold: _debugHold(map['debug_hold'], base.debugHold),
      backgroundColorHex:
          map['background_color']?.toString() ?? base.backgroundColorHex,
      backgroundImage:
          map['background_image']?.toString() ?? base.backgroundImage,
      icon: map['icon']?.toString() ?? base.icon,
      title: map['title']?.toString() ?? base.title,
      subtitle: map['subtitle']?.toString() ?? base.subtitle,
      showProgressBar: _boolOr(map['progress_bar'], base.showProgressBar),
      showPercentText: _boolOr(map['percent_text'], base.showPercentText),
      progressTrackColorHex:
          map['progress_track_color']?.toString() ?? base.progressTrackColorHex,
      progressFillColorHex:
          map['progress_fill_color']?.toString() ?? base.progressFillColorHex,
      percentTextColorHex:
          map['percent_text_color']?.toString() ?? base.percentTextColorHex,
      androidPackageName:
          map['android_package']?.toString() ?? base.androidPackageName,
      launchBackgroundHex: _hexOrNull(map['launch_background_color']) ??
          base.launchBackgroundHex,
      launchIconPath: map['launch_icon']?.toString() ?? base.launchIconPath,
      launchIconBackgroundHex:
          _hexOrNull(map['launch_icon_background_color']) ??
              base.launchIconBackgroundHex,
      launchBrandingPath:
          map['launch_branding']?.toString() ?? base.launchBrandingPath,
      androidPrewarm: _boolOr(map['android_prewarm'], base.androidPrewarm),
      androidGpuPrewarm:
          _boolOr(map['android_gpu_prewarm'], base.androidGpuPrewarm),
      androidDeferStartup:
          _boolOr(map['android_defer_startup'], base.androidDeferStartup),
      androidComponentFactory: _boolOr(
        map['android_component_factory'],
        base.androidComponentFactory,
      ),
      darkMode: _darkModeOr(map['dark'], base.darkMode),
      imageOptimizer: ImageOptimizerOptions.fromYaml(
        map['image_optimization'] ?? map['optimize_images'],
        fallback: base.imageOptimizer,
      ),
    );

    final rawFlavors = map['flavors'];
    if (rawFlavors == null) return resolved;

    final flavorNames = <String, String>{};
    final flavorCfgs = <String, YamlSplashConfig>{};
    if (rawFlavors is YamlList) {
      for (final f in rawFlavors) {
        final name = f.toString();
        flavorNames[name] = name;
        flavorCfgs[name] = resolved._withFlavor(name);
      }
    } else if (rawFlavors is YamlMap) {
      for (final entry in rawFlavors.entries) {
        final key = entry.key.toString();
        final val = entry.value;
        if (val is YamlMap) {
          final cfg = YamlSplashConfig._fromMap(
            val,
            fallback: resolved,
            defaultFlavor: key,
          );
          flavorNames[key] = cfg.flavor ?? key;
          flavorCfgs[key] = cfg;
        } else {
          final dartFlavor = val.toString();
          flavorNames[key] = dartFlavor;
          flavorCfgs[key] = resolved._withFlavor(dartFlavor);
        }
      }
    }

    return resolved._withFlavors(flavorNames, flavorCfgs);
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

  /// Discovers per-flavor YAML files
  /// (`flutter_custom_native_splash-<flavor>.yaml`, `.yaml`, or `_yaml`)
  /// in [projectRoot].
  static Map<String, YamlSplashConfig> discoverFlavorFiles(
    String projectRoot, {
    YamlSplashConfig? baseConfig,
  }) {
    final dir = Directory(projectRoot);
    if (!dir.existsSync()) return const {};
    final pattern = RegExp(
      r'^flutter_custom_native_splash[-_.]([a-zA-Z0-9_]+)\.ya?ml$',
    );
    final entries = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    final out = <String, YamlSplashConfig>{};
    for (final file in entries) {
      final m = pattern.firstMatch(p.basename(file.path));
      if (m == null) continue;
      final flavorKey = m.group(1)!;
      out[flavorKey] = YamlSplashConfig.fromYamlString(
        file.readAsStringSync(),
        fallback: baseConfig,
        defaultFlavor: flavorKey,
      );
    }
    return out;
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

  /// Resolved per-flavor configurations (`flavorKey -> merged config`).
  final Map<String, YamlSplashConfig> flavorConfigs;

  /// Constructor/widget parameter name representing loading percent (`0..100`).
  final String percentParam;

  /// `MethodChannel` name shared between Dart and native splash code.
  final String channelName;

  /// Minimum splash display duration in milliseconds.
  final int minDurationMs;

  /// Maximum timeout in milliseconds before auto-dismissing the splash.
  final int maxTimeoutMs;

  /// Highest percent the native progress bar reaches (1-100).
  final int nativeProgressMax;
  final String debugHold;

  /// Progress bar animation duration in milliseconds.
  final int progressAnimMs;

  /// Folder (relative to the project) where `generate` writes comparison
  /// screenshots (`screenshots` in YAML); `null` disables them.
  final String? screenshots;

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

  /// Android system splash background; `null` keeps the translucent window.
  final String? launchBackgroundHex;
  final String? launchIconPath;
  final String? launchIconBackgroundHex;
  final String? launchBrandingPath;

  /// Dark theme mode (`'auto'`, `'true'`, or `'false'`).
  final String darkMode;

  /// Pre-inflate & measure Android splash on a worker thread.
  final bool androidPrewarm;

  /// Pre-warm Android RenderThread/Skia cache offscreen.
  final bool androidGpuPrewarm;

  /// Defer `androidx.startup.InitializationProvider` until after Frame 1.
  final bool androidDeferStartup;

  /// Use `SplashComponentFactory` + `SplashApplication` on API 28+.
  final bool androidComponentFactory;

  /// Automatic image optimization settings (`image_optimization` in YAML).
  final ImageOptimizerOptions imageOptimizer;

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
        nativeProgressMax: nativeProgressMax,
        debugHold: debugHold,
        progressAnimMs: progressAnimMs,
        channelName: channelName,
        androidPackageName: androidPackageName,
        launchBackgroundHex: launchBackgroundHex,
        launchIconPath: launchIconPath,
        launchIconBackgroundHex: launchIconBackgroundHex,
        launchBrandingPath: launchBrandingPath,
        imageOptimizer: imageOptimizer,
        androidPrewarm: androidPrewarm,
        androidGpuPrewarm: androidGpuPrewarm,
        androidDeferStartup: androidDeferStartup,
        androidComponentFactory: androidComponentFactory,
      );

  YamlSplashConfig _withFlavor(String dartFlavor) => YamlSplashConfig(
        ios: ios,
        android: android,
        flutterSplashPath: flutterSplashPath,
        flavor: dartFlavor,
        flavors: flavors,
        flavorConfigs: flavorConfigs,
        percentParam: percentParam,
        channelName: channelName,
        minDurationMs: minDurationMs,
        maxTimeoutMs: maxTimeoutMs,
        nativeProgressMax: nativeProgressMax,
        debugHold: debugHold,
        progressAnimMs: progressAnimMs,
        backgroundColorHex: backgroundColorHex,
        backgroundImage: backgroundImage,
        icon: icon,
        title: title,
        subtitle: subtitle,
        showProgressBar: showProgressBar,
        showPercentText: showPercentText,
        progressTrackColorHex: progressTrackColorHex,
        progressFillColorHex: progressFillColorHex,
        percentTextColorHex: percentTextColorHex,
        androidPackageName: androidPackageName,
        imageOptimizer: imageOptimizer,
        launchBackgroundHex: launchBackgroundHex,
        launchIconPath: launchIconPath,
        launchIconBackgroundHex: launchIconBackgroundHex,
        launchBrandingPath: launchBrandingPath,
        darkMode: darkMode,
        androidPrewarm: androidPrewarm,
        androidGpuPrewarm: androidGpuPrewarm,
        androidDeferStartup: androidDeferStartup,
        androidComponentFactory: androidComponentFactory,
      );

  YamlSplashConfig _withFlavors(
    Map<String, String> names,
    Map<String, YamlSplashConfig> configs,
  ) =>
      YamlSplashConfig(
        ios: ios,
        android: android,
        flutterSplashPath: flutterSplashPath,
        flavor: flavor,
        flavors: names,
        flavorConfigs: configs,
        percentParam: percentParam,
        channelName: channelName,
        minDurationMs: minDurationMs,
        maxTimeoutMs: maxTimeoutMs,
        nativeProgressMax: nativeProgressMax,
        debugHold: debugHold,
        progressAnimMs: progressAnimMs,
        backgroundColorHex: backgroundColorHex,
        backgroundImage: backgroundImage,
        icon: icon,
        title: title,
        subtitle: subtitle,
        showProgressBar: showProgressBar,
        showPercentText: showPercentText,
        progressTrackColorHex: progressTrackColorHex,
        progressFillColorHex: progressFillColorHex,
        percentTextColorHex: percentTextColorHex,
        androidPackageName: androidPackageName,
        imageOptimizer: imageOptimizer,
        launchBackgroundHex: launchBackgroundHex,
        launchIconPath: launchIconPath,
        launchIconBackgroundHex: launchIconBackgroundHex,
        launchBrandingPath: launchBrandingPath,
        darkMode: darkMode,
        androidPrewarm: androidPrewarm,
        androidGpuPrewarm: androidGpuPrewarm,
        androidDeferStartup: androidDeferStartup,
        androidComponentFactory: androidComponentFactory,
      );

  static String? _hexOrNull(Object? value) {
    if (value == null) return null;
    final v = value.toString().trim();
    if (v == 'auto') return v;
    return v.startsWith('#') ? v : '#$v';
  }

  static bool _boolOr(Object? value, bool fallback) =>
      value is bool ? value : fallback;

  static int _intOr(Object? value, int fallback) =>
      value is int ? value : fallback;

  static String _debugHold(Object? value, String fallback) {
    if (value is bool) return value ? 'native' : 'off';
    if (value is String) {
      final v = value.trim().toLowerCase();
      if (v == 'off' || v == 'native' || v == 'storyboard') return v;
    }
    return fallback;
  }

  static String _darkModeOr(Object? value, String fallback) {
    if (value is bool) return value ? 'true' : 'false';
    if (value is String) {
      final v = value.trim().toLowerCase();
      if (v == 'auto' || v == 'true' || v == 'false') return v;
    }
    return fallback;
  }
}
