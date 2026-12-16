import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_custom_native_splash/src/real_capture/compare_report.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/host_app.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Function signature for executing external commands (injectable for tests).
typedef ProcessRunner = Future<ProcessResult> Function(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
  bool binaryStdout,
});

/// Function signature for comparing captured goldens against previews.
typedef CompareCallback = Future<bool> Function({
  required String goldensDir,
  required String previewDir,
});

/// Device display geometry and model metadata recorded alongside captures.
class DeviceInfo {
  const DeviceInfo({
    required this.widthPx,
    required this.heightPx,
    required this.scale,
    required this.model,
    this.statusBarPx,
    this.navBarPx,
    this.fontScale,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) => DeviceInfo(
        widthPx: (json['widthPx'] as num).toInt(),
        heightPx: (json['heightPx'] as num).toInt(),
        scale: (json['scale'] as num).toDouble(),
        model: json['model'] as String? ?? 'unknown',
        statusBarPx: (json['statusBarPx'] as num?)?.toInt(),
        navBarPx: (json['navBarPx'] as num?)?.toInt(),
        fontScale: (json['fontScale'] as num?)?.toDouble(),
      );

  final int widthPx;
  final int heightPx;
  final double scale;
  final String model;
  final int? statusBarPx;
  final int? navBarPx;
  final double? fontScale;

  Map<String, dynamic> toJson() => {
        'widthPx': widthPx,
        'heightPx': heightPx,
        'scale': scale,
        'model': model,
        if (statusBarPx != null) 'statusBarPx': statusBarPx,
        if (navBarPx != null) 'navBarPx': navBarPx,
        if (fontScale != null) 'fontScale': fontScale,
      };
}

/// Abstract interface for driving an emulator or simulator to capture
/// native splash screenshots.
abstract class DeviceCapture {
  Future<DeviceInfo> info();
  Future<void> setTheme(String theme);
  Future<void> freezeStatusBar();
  Future<void> install(String hostRoot);
  Future<void> launch({required int percent});
  Future<Uint8List> screenshot();
}

Future<ProcessResult> _defaultRunner(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
  bool binaryStdout = false,
}) =>
    Process.run(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      stdoutEncoding: binaryStdout ? null : systemEncoding,
    );

/// Captures native splash screenshots from an Android emulator/device via `adb`.
class AndroidDeviceCapture implements DeviceCapture {
  AndroidDeviceCapture(
    this.serial, {
    this.packageName = 'com.example.splashhost.splash_host',
    ProcessRunner? runner,
  }) : _run = runner ?? _defaultRunner;

  final String serial;
  final String packageName;
  final ProcessRunner _run;

  @override
  Future<DeviceInfo> info() async {
    final sizeRes = await _run('adb', ['-s', serial, 'shell', 'wm', 'size']);
    final densityRes =
        await _run('adb', ['-s', serial, 'shell', 'wm', 'density']);
    final modelRes = await _run(
      'adb',
      ['-s', serial, 'shell', 'getprop', 'ro.product.model'],
    );

    final sizeMatch =
        RegExp(r'(\d+)x(\d+)').firstMatch(sizeRes.stdout.toString());
    final width = sizeMatch != null ? int.parse(sizeMatch.group(1)!) : 1080;
    final height = sizeMatch != null ? int.parse(sizeMatch.group(2)!) : 2400;

    final densMatch = RegExp(r'(\d+)').firstMatch(densityRes.stdout.toString());
    final dpi = densMatch != null ? int.parse(densMatch.group(1)!) : 420;

    final model = modelRes.stdout.toString().trim();
    final fontRes = await _run(
      'adb',
      ['-s', serial, 'shell', 'settings', 'get', 'system', 'font_scale'],
    );
    final fontScale = double.tryParse(fontRes.stdout.toString().trim());
    final windowRes =
        await _run('adb', ['-s', serial, 'shell', 'dumpsys', 'window']);
    final windowDump = windowRes.stdout.toString();
    final statusMatch = RegExp(
      r'type=statusBars frame=\[0,0\]\[\d+,(\d+)\]',
    ).firstMatch(windowDump);
    final navMatch = RegExp(
      r'type=navigationBars frame=\[0,(\d+)\]\[\d+,(\d+)\]',
    ).firstMatch(windowDump);
    return DeviceInfo(
      widthPx: width,
      heightPx: height,
      scale: dpi / 160.0,
      model: model.isEmpty ? 'android' : model,
      statusBarPx:
          statusMatch != null ? int.parse(statusMatch.group(1)!) : null,
      navBarPx: navMatch != null
          ? int.parse(navMatch.group(2)!) - int.parse(navMatch.group(1)!)
          : null,
      fontScale: fontScale,
    );
  }

  @override
  Future<void> setTheme(String theme) async {
    final mode = theme == 'dark' ? 'yes' : 'no';
    await _run(
      'adb',
      ['-s', serial, 'shell', 'cmd', 'uimode', 'night', mode],
    );
  }

  @override
  Future<void> freezeStatusBar() async {
    await _run(
      'adb',
      [
        '-s',
        serial,
        'shell',
        'settings',
        'put',
        'global',
        'sysui_demo_allowed',
        '1',
      ],
    );
    await _run(
      'adb',
      [
        '-s',
        serial,
        'shell',
        'am',
        'broadcast',
        '-a',
        'com.android.systemui.demo',
        '-e',
        'command',
        'enter',
      ],
    );
    await _run(
      'adb',
      [
        '-s',
        serial,
        'shell',
        'am',
        'broadcast',
        '-a',
        'com.android.systemui.demo',
        '-e',
        'command',
        'clock',
        '-e',
        'hhmm',
        '0941',
      ],
    );
    await _run(
      'adb',
      [
        '-s',
        serial,
        'shell',
        'am',
        'broadcast',
        '-a',
        'com.android.systemui.demo',
        '-e',
        'command',
        'network',
        '-e',
        'wifi',
        'show',
        '-e',
        'level',
        '4',
      ],
    );
    await _run(
      'adb',
      [
        '-s',
        serial,
        'shell',
        'am',
        'broadcast',
        '-a',
        'com.android.systemui.demo',
        '-e',
        'command',
        'battery',
        '-e',
        'level',
        '100',
        '-e',
        'plugged',
        'false',
      ],
    );
    await _run(
      'adb',
      [
        '-s',
        serial,
        'shell',
        'am',
        'broadcast',
        '-a',
        'com.android.systemui.demo',
        '-e',
        'command',
        'notifications',
        '-e',
        'visible',
        'false',
      ],
    );
  }

  @override
  Future<void> install(String hostRoot) async {
    final buildRes = await _run(
      'flutter',
      ['build', 'apk', '--debug'],
      workingDirectory: hostRoot,
    );
    if (buildRes.exitCode != 0) {
      throw ProcessException(
        'flutter',
        ['build', 'apk', '--debug'],
        buildRes.stderr.toString(),
        buildRes.exitCode,
      );
    }
    final apkPath =
        p.join(hostRoot, 'build/app/outputs/flutter-apk/app-debug.apk');
    final installRes =
        await _run('adb', ['-s', serial, 'install', '-r', apkPath]);
    if (installRes.exitCode != 0) {
      throw ProcessException(
        'adb',
        ['-s', serial, 'install', '-r', apkPath],
        installRes.stderr.toString(),
        installRes.exitCode,
      );
    }
  }

  @override
  Future<void> launch({required int percent}) async {
    await _run('adb', ['-s', serial, 'shell', 'am', 'force-stop', packageName]);
    await _run('adb', [
      '-s',
      serial,
      'shell',
      'am',
      'start',
      '-W',
      '-n',
      '$packageName/.SplashActivity',
      '--ei',
      'splash_preview_percent',
      '$percent',
    ]);
  }

  @override
  Future<Uint8List> screenshot() async {
    final res = await _run(
      'adb',
      ['-s', serial, 'exec-out', 'screencap', '-p'],
      binaryStdout: true,
    );
    return Uint8List.fromList(res.stdout as List<int>);
  }
}

/// Captures native splash screenshots from an iOS simulator via `xcrun simctl`.
class IosSimCapture implements DeviceCapture {
  IosSimCapture(
    this.udid, {
    this.bundleId = 'com.example.splashhost.splashHost',
    ProcessRunner? runner,
  }) : _run = runner ?? _defaultRunner;

  final String udid;
  final String bundleId;
  final ProcessRunner _run;

  @override
  Future<DeviceInfo> info() async {
    final png = await screenshot();
    final decoded = img.decodeImage(png);
    final width = decoded?.width ?? 1206;
    final height = decoded?.height ?? 2622;

    final listRes = await _run('xcrun', ['simctl', 'list', 'devices', '-j']);
    var model = 'iPhone 16 Pro';
    try {
      final json =
          jsonDecode(listRes.stdout.toString()) as Map<String, dynamic>;
      final devices = json['devices'] as Map<String, dynamic>? ?? {};
      for (final runtime in devices.values) {
        if (runtime is List) {
          for (final d in runtime) {
            if (d is Map && d['udid'] == udid) {
              model = d['name'] as String? ?? model;
            }
          }
        }
      }
    } on FormatException {
      // Fallback to default model name if JSON parsing fails.
    }

    final scale = width >= 1100 ? 3.0 : 2.0;
    return DeviceInfo(
      widthPx: width,
      heightPx: height,
      scale: scale,
      model: model,
    );
  }

  @override
  Future<void> setTheme(String theme) async {
    final mode = theme == 'dark' ? 'dark' : 'light';
    await _run('xcrun', ['simctl', 'ui', udid, 'appearance', mode]);
  }

  @override
  Future<void> freezeStatusBar() async {
    await _run('xcrun', [
      'simctl',
      'status_bar',
      udid,
      'override',
      '--time',
      '9:41',
      '--batteryLevel',
      '100',
      '--cellularBars',
      '4',
    ]);
  }

  @override
  Future<void> install(String hostRoot) async {
    final buildRes = await _run(
      'flutter',
      ['build', 'ios', '--simulator', '--debug'],
      workingDirectory: hostRoot,
    );
    if (buildRes.exitCode != 0) {
      throw ProcessException(
        'flutter',
        ['build', 'ios', '--simulator', '--debug'],
        buildRes.stderr.toString(),
        buildRes.exitCode,
      );
    }
    final appPath = p.join(hostRoot, 'build/ios/iphonesimulator/Runner.app');
    final installRes =
        await _run('xcrun', ['simctl', 'install', udid, appPath]);
    if (installRes.exitCode != 0) {
      throw ProcessException(
        'xcrun',
        ['simctl', 'install', udid, appPath],
        installRes.stderr.toString(),
        installRes.exitCode,
      );
    }
  }

  @override
  Future<void> launch({required int percent}) async {
    await _run('xcrun', [
      'simctl',
      'launch',
      '--terminate-running-process',
      udid,
      bundleId,
      '-splashPreviewPercent',
      '$percent',
    ]);
  }

  @override
  Future<Uint8List> screenshot() async {
    final tmp = Directory.systemTemp.createTempSync('ios_shot_');
    final outPath = p.join(tmp.path, 'shot.png');
    try {
      final res = await _run(
        'xcrun',
        ['simctl', 'io', udid, 'screenshot', outPath],
        binaryStdout: true,
      ).timeout(const Duration(seconds: 20));
      final file = File(outPath);
      if (file.existsSync()) {
        return file.readAsBytesSync();
      }
      return Uint8List.fromList(res.stdout as List<int>);
    } finally {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    }
  }
}

/// Polls [DeviceCapture.screenshot] until two consecutive frames are
/// byte-identical (or [timeout] expires).
Future<Uint8List> captureStableFrame(
  DeviceCapture device, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 700));
  final deadline = DateTime.now().add(timeout);
  var prev = await device.screenshot();
  while (DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final next = await device.screenshot();
    if (next.isNotEmpty && _bytesEqual(prev, next)) return next;
    prev = next;
  }
  return prev;
}

bool _bytesEqual(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Resolves a booted Android or iOS device automatically.
Future<DeviceCapture> detectBootedDevice(String platform) async {
  if (platform == 'android') {
    final res = await Process.run('adb', ['devices']);
    for (final line in res.stdout.toString().split('\n')) {
      final parts = line.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[1] == 'device') {
        return AndroidDeviceCapture(parts[0]);
      }
    }
    throw StateError('No booted Android device/emulator found');
  }
  final res = await Process.run(
    'xcrun',
    ['simctl', 'list', 'devices', 'booted', '-j'],
  );
  final json = jsonDecode(res.stdout.toString()) as Map<String, dynamic>;
  final devices = json['devices'] as Map<String, dynamic>? ?? {};
  for (final runtime in devices.values) {
    if (runtime is List) {
      for (final d in runtime) {
        if (d is Map && d['state'] == 'Booted') {
          return IosSimCapture(d['udid'] as String);
        }
      }
    }
  }
  throw StateError('No booted iOS simulator found');
}

/// Runs the `real_capture` CLI. Returns `0` on success, `1` on failure.
Future<int> runRealCaptureCli(
  List<String> args, {
  Future<DeviceCapture> Function(String platform)? deviceFactory,
  CompareCallback? compareOverride,
}) async {
  var corpusPath = 'tool/real_capture/corpus.yaml';
  var outDir = 'test/goldens/real';
  var platformArg = 'both';
  String? entryFilter;
  String? themeFilter;
  var checkMode = false;
  var skipExisting = false;
  var goldensDir = 'test/goldens/real';

  for (final arg in args) {
    if (arg == '--check') {
      checkMode = true;
    } else if (arg == '--skip-existing') {
      skipExisting = true;
    } else if (arg.startsWith('--corpus=')) {
      corpusPath = arg.substring('--corpus='.length);
    } else if (arg.startsWith('--out=')) {
      outDir = arg.substring('--out='.length);
    } else if (arg.startsWith('--platform=')) {
      platformArg = arg.substring('--platform='.length);
    } else if (arg.startsWith('--entry=')) {
      entryFilter = arg.substring('--entry='.length);
    } else if (arg.startsWith('--theme=')) {
      themeFilter = arg.substring('--theme='.length);
    } else if (arg.startsWith('--goldens=')) {
      goldensDir = arg.substring('--goldens='.length);
    }
  }

  if (checkMode && !args.any((a) => a.startsWith('--out='))) {
    outDir = 'build/real';
  }

  final entries = loadCorpus(corpusPath).where((e) {
    if (entryFilter == null) return true;
    final wanted = entryFilter.split(',').toSet();
    return wanted.contains(e.id);
  }).toList();

  final platforms =
      platformArg == 'both' ? const ['android', 'ios'] : [platformArg];

  final makeDevice = deviceFactory ?? detectBootedDevice;
  final workDir = Directory.systemTemp.createTempSync('real_capture_host_');

  try {
    for (final platform in platforms) {
      final device = await makeDevice(platform);
      await device.freezeStatusBar();
      final info = await device.info();

      for (var i = 0; i < entries.length; i++) {
        final entry = entries[i];
        final maxPct =
            (entry.yamlOverrides['native_progress_max'] as int?) ?? 100;
        final percents = <int>{0, 25, 50.clamp(0, maxPct), maxPct}.toList()
          ..sort();
        final themes = entry.themes
            .where((t) => themeFilter == null || t == themeFilter)
            .toList();

        if (skipExisting &&
            themes.every((theme) {
              final dir = p.join(outDir, entry.id, platform, theme);
              return File(p.join(dir, 'meta.json')).existsSync() &&
                  percents.every((pct) {
                    final f = File(p.join(dir, '$pct.png'));
                    return f.existsSync() && f.lengthSync() > 0;
                  });
            })) {
          stdout.writeln(
            '[${i + 1}/${entries.length}] ${entry.id} ($platform) [skipped]',
          );
          continue;
        }

        stdout.writeln('[${i + 1}/${entries.length}] ${entry.id} ($platform)');
        final hostRoot = await HostApp.prepare(
          entry,
          workDir: workDir.path,
          reuseHost: true,
        );
        await device.install(hostRoot);

        for (final theme in themes) {
          await device.setTheme(theme);
          final targetDir = Directory(p.join(outDir, entry.id, platform, theme))
            ..createSync(recursive: true);

          File(p.join(targetDir.path, 'meta.json')).writeAsStringSync(
            const JsonEncoder.withIndent('  ').convert({
              ...info.toJson(),
              'entry': entry.id,
              'platform': platform,
              'theme': theme,
              'date': DateTime.now().toUtc().toIso8601String(),
            }),
          );

          for (final pct in percents) {
            await device.launch(percent: pct);
            final bytes = await captureStableFrame(device);
            File(p.join(targetDir.path, '$pct.png')).writeAsBytesSync(bytes);
          }
        }
      }
    }
  } finally {
    if (workDir.existsSync()) {
      workDir.deleteSync(recursive: true);
    }
  }

  if (checkMode) {
    final previewDir = p.join(outDir, 'previews');
    if (compareOverride != null) {
      final ok = await compareOverride(
        goldensDir: goldensDir,
        previewDir: previewDir,
      );
      return ok ? 0 : 1;
    }

    final previewHostDir = Directory.systemTemp.createTempSync('preview_host_');
    try {
      for (final platform in platforms) {
        for (final entry in entries) {
          final themes = entry.themes
              .where((t) => themeFilter == null || t == themeFilter)
              .toList();
          for (final theme in themes) {
            final metaFile = File(
              p.join(outDir, entry.id, platform, theme, 'meta.json'),
            );
            if (!metaFile.existsSync()) continue;
            final info = DeviceInfo.fromJson(
              jsonDecode(metaFile.readAsStringSync()) as Map<String, dynamic>,
            );
            final maxPct =
                (entry.yamlOverrides['native_progress_max'] as int?) ?? 100;
            final percents = <int>{0, 25, 50.clamp(0, maxPct), maxPct}.toList()
              ..sort();
            final hostRoot = await HostApp.prepare(
              entry,
              workDir: previewHostDir.path,
              reuseHost: true,
            );
            await ScreenshotRenderer.runNativePreview(
              projectRoot: hostRoot,
              outputDir: p.join(previewDir, entry.id, platform, theme),
              platform: platform,
              flavor: entry.flavor ?? 'default',
              device: info,
              theme: theme,
              statusBar: 'demo',
              percents: percents,
            );
          }
        }
      }
    } finally {
      if (previewHostDir.existsSync()) {
        previewHostDir.deleteSync(recursive: true);
      }
    }

    final summary = await compareAll(
      goldensDir: outDir,
      previewDir: previewDir,
    );
    stdout.writeln('Report: ${summary.reportPath}');
    return summary.allPassed ? 0 : 1;
  }

  return 0;
}
