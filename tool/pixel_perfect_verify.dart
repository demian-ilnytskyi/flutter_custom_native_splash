import 'dart:io';

import 'package:flutter_custom_native_splash/generator.dart';

/// Compares Flutter reference screenshot against iOS & Android screenshots.
///
/// Usage:
/// ```sh
/// dart run tool/pixel_perfect_verify.dart \
///   --flutter=build/splash_flutter.png \
///   --ios=build/splash_ios.png \
///   --android=build/splash_android.png \
///   --max-diff=0.05
/// ```
void main(List<String> args) {
  String? flutterPath;
  String? iosPath;
  String? androidPath;
  var maxDiff = 0.05;

  for (final arg in args) {
    if (arg.startsWith('--flutter=')) {
      flutterPath = arg.substring('--flutter='.length);
    } else if (arg.startsWith('--ios=')) {
      iosPath = arg.substring('--ios='.length);
    } else if (arg.startsWith('--android=')) {
      androidPath = arg.substring('--android='.length);
    } else if (arg.startsWith('--max-diff=')) {
      maxDiff = double.parse(arg.substring('--max-diff='.length));
    }
  }

  if (flutterPath == null) {
    stderr.writeln('Missing --flutter=<path.png>');
    exitCode = 2;
    return;
  }

  final flutterBytes = File(flutterPath).readAsBytesSync();
  var failed = false;

  for (final entry in {'ios': iosPath, 'android': androidPath}.entries) {
    final path = entry.value;
    if (path == null) continue;
    final result = PixelDiff.comparePngBytes(
      flutterBytes,
      File(path).readAsBytesSync(),
      maxDiffRatio: maxDiff,
    );
    stdout.writeln(
      '${entry.key}: diff=${(result.diffRatio * 100).toStringAsFixed(2)}% '
      'maxDelta=${result.maxChannelDelta} passed=${result.passed}',
    );
    if (!result.passed) failed = true;
  }

  if (failed) exitCode = 1;
}
