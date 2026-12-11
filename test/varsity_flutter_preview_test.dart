import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/pixel_diff.dart';
import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'support_text_bands.dart';

const _base = 'build/varsity_real/pistemapper_varsity/android';
const _project = '/Volumes/External/piste-mapper/pistemapper-flutter';

Uint8List _mask(Uint8List png) {
  final im = img.decodePng(png)!;
  for (final r in const [
    [0, 150],
    [2600, 2720],
    [2900, 2992],
  ]) {
    img.fillRect(
      im,
      x1: 0,
      y1: r[0],
      x2: im.width,
      y2: r[1],
      color: img.ColorRgb8(0, 0, 0),
    );
  }
  return Uint8List.fromList(img.encodePng(im));
}

void main() {
  final real = File('$_base/flutter/0.png');
  final meta = File('$_base/light/meta.json');
  final skip = !real.existsSync() || !meta.existsSync();

  test(
    'simulated Flutter preview matches real Flutter emulator capture <= 3%',
    () {
      final info = DeviceInfo.fromJson(
        jsonDecode(meta.readAsStringSync()) as Map<String, dynamic>,
      );
      final ir = DartSplashParser.parseFile(
        projectRoot: _project,
        filePath: 'lib/pages/splash_page/splash_page.dart',
        flavor: 'varsity',
        deviceDp: (
          width: info.widthPx / info.scale,
          height: info.heightPx / info.scale,
        ),
      );
      final tmp = Directory.systemTemp.createTempSync('flutter_preview_');
      try {
        ScreenshotRenderer.renderFlutterPreview(
          projectRoot: _project,
          ir: ir,
          outputDir: tmp.path,
          device: info,
        );
        final res = PixelDiff.comparePngBytes(
          _mask(real.readAsBytesSync()),
          _mask(
            File(p.join(tmp.path, 'flutter_android_splash_0.png'))
                .readAsBytesSync(),
          ),
          maxDiffRatio: 0.03,
        );
        expect(
          res.passed,
          isTrue,
          reason: 'flutter preview diff='
              '${(res.diffRatio * 100).toStringAsFixed(3)}%',
        );
        final prev = varsityBands(
          File(p.join(tmp.path, 'flutter_android_splash_0.png'))
              .readAsBytesSync(),
        );
        final realBands = varsityBands(real.readAsBytesSync());
        for (final pair in [
          ('header', realBands.header, prev.header),
          ('title', realBands.title, prev.title),
          ('subtitle', realBands.subtitle, prev.subtitle),
        ]) {
          expect(
            (pair.$2!.top - pair.$3!.top).abs(),
            lessThanOrEqualTo(6),
            reason:
                '${pair.$1} top real=${pair.$2!.top} preview=${pair.$3!.top}',
          );
        }
      } finally {
        tmp.deleteSync(recursive: true);
      }
    },
    skip: skip ? 'Local pistemapper_varsity emulator captures absent' : false,
  );
}
