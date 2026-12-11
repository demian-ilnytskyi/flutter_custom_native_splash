import 'dart:convert';
import 'dart:io';

import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:path/path.dart' as p;

void main(List<String> args) {
  const goldenDir = 'build/varsity_real/pistemapper_varsity/android/light';
  const projectRoot = '/Volumes/External/piste-mapper/pistemapper-flutter';
  final outDir = args.isNotEmpty ? args.first : 'build/varsity_flutter_prev';
  final info = DeviceInfo.fromJson(
    jsonDecode(File(p.join(goldenDir, 'meta.json')).readAsStringSync())
        as Map<String, dynamic>,
  );
  final ir = DartSplashParser.parseFile(
    projectRoot: projectRoot,
    filePath: 'lib/pages/splash_page/splash_page.dart',
    flavor: 'varsity',
    deviceDp: (
      width: info.widthPx / info.scale,
      height: info.heightPx / info.scale,
    ),
  );
  ScreenshotRenderer.renderFlutterPreview(
    projectRoot: projectRoot,
    ir: ir,
    outputDir: outDir,
    device: info,
  );
}
