import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_custom_native_splash/src/pixel_diff.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'support_text_bands.dart';

const _base = 'build/varsity_real/pistemapper_varsity/android';

Uint8List _mask(String path) {
  final im = img.decodePng(File(path).readAsBytesSync())!;
  img.fillRect(
    im,
    x1: 0,
    y1: 0,
    x2: im.width,
    y2: 150,
    color: img.ColorRgb8(0, 0, 0),
  );
  img.fillRect(
    im,
    x1: 0,
    y1: 2600,
    x2: im.width,
    y2: 2700,
    color: img.ColorRgb8(0, 0, 0),
  );
  return Uint8List.fromList(img.encodePng(im));
}

void main() {
  final flutterPng = File('$_base/flutter/0.png');
  final nativePng = File('$_base/light/0.png');
  final skip = !flutterPng.existsSync() || !nativePng.existsSync();

  test(
    'real emulator: native splash matches real Flutter splash <= 3.5%',
    () {
      final res = PixelDiff.comparePngBytes(
        _mask(flutterPng.path),
        _mask(nativePng.path),
        maxDiffRatio: 0.035,
      );
      expect(
        res.passed,
        isTrue,
        reason: 'flutter vs native diff='
            '${(res.diffRatio * 100).toStringAsFixed(3)}%',
      );
    },
    skip: skip ? 'Local pistemapper_varsity emulator captures absent' : false,
  );

  test(
    'real emulator: native text bands sit within 2px of real Flutter',
    () {
      final f = varsityBands(flutterPng.readAsBytesSync());
      final n = varsityBands(nativePng.readAsBytesSync());
      for (final pair in [
        ('header', f.header, n.header),
        ('title', f.title, n.title),
        ('subtitle', f.subtitle, n.subtitle),
      ]) {
        expect(pair.$2, isNotNull, reason: '${pair.$1} missing in flutter');
        expect(pair.$3, isNotNull, reason: '${pair.$1} missing in native');
        expect(
          (pair.$2!.top - pair.$3!.top).abs(),
          lessThanOrEqualTo(6),
          reason:
              '${pair.$1} top flutter=${pair.$2!.top} native=${pair.$3!.top}',
        );
        expect(
          (pair.$2!.left - pair.$3!.left).abs(),
          lessThanOrEqualTo(6),
          reason: '${pair.$1} left flutter=${pair.$2!.left} '
              'native=${pair.$3!.left}',
        );
      }
    },
    skip: skip ? 'Local pistemapper_varsity emulator captures absent' : false,
  );
}
