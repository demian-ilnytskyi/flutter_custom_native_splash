import 'dart:io';

import 'package:flutter_custom_native_splash/src/image_optimizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('opt_test_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  File writePng(int w, int h) {
    final image = img.Image(width: w, height: h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        image.setPixelRgb(x, y, x % 256, y % 256, (x + y) % 256);
      }
    }
    return File('${tmp.path}/a.png')..writeAsBytesSync(img.encodePng(image));
  }

  test('disabled returns null', () {
    final f = writePng(40, 40);
    expect(
      ImageOptimizer.optimize(f, ImageOptimizerOptions.disabled,
          android: false,),
      isNull,
    );
  });

  test('downscales wide images on iOS', () {
    final f = writePng(400, 100);
    final out = ImageOptimizer.optimize(
      f,
      const ImageOptimizerOptions(maxWidth: 200),
      android: false,
    )!;
    expect(img.decodeImage(out.bytes)!.width, 200);
  });

  test('skips svg and non rasters', () {
    final f = File('${tmp.path}/a.svg')..writeAsStringSync('<svg/>');
    expect(
      ImageOptimizer.optimize(f, const ImageOptimizerOptions(), android: true),
      isNull,
    );
  });

  layoutTests();
  optionTests();

  test('fromYaml parses bool and map', () {
    expect(ImageOptimizerOptions.fromYaml(false).enabled, isFalse);
    final o = ImageOptimizerOptions.fromYaml(
      {'max_width': false, 'quality': 60, 'android_webp': false},
    );
    expect(o.maxWidth, isNull);
    expect(o.quality, 60);
    expect(o.androidWebp, isFalse);
    expect(ImageOptimizerOptions.fromYaml(null).maxWidth, 1920);
  });
}

void layoutTests() {
  group('fit to layout', () {
    test('small layout width shrinks the cap', () {
      const o = ImageOptimizerOptions();
      expect(o.effectiveMaxWidth(70), 280);
      expect(o.effectiveMaxWidth(null), 1920);
      expect(o.effectiveMaxWidth(1000), 1920);
    });

    test('fit_to_layout false keeps global cap', () {
      final o = ImageOptimizerOptions.fromYaml({'fit_to_layout': false});
      expect(o.effectiveMaxWidth(70), 1920);
    });

    test('optimize downsizes a large logo used at 70dp', () {
      final tmp = Directory.systemTemp.createTempSync('opt_fit_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final image = img.Image(width: 1500, height: 1400);
      for (var y = 0; y < 1400; y++) {
        for (var x = 0; x < 1500; x++) {
          image.setPixelRgba(x, y, x % 256, y % 256, 90, 255);
        }
      }
      final f = File('${tmp.path}/logo.png')
        ..writeAsBytesSync(img.encodePng(image));
      final out = ImageOptimizer.optimize(
        f,
        const ImageOptimizerOptions(androidWebp: false),
        android: true,
        layoutWidth: 70,
      )!;
      expect(img.decodeImage(out.bytes)!.width, 280);
    });
  });
}

void optionTests() {
  group('yaml options', () {
    test('parses all keys', () {
      final o = ImageOptimizerOptions.fromYaml({
        'quality': 55,
        'ios_quality': 70,
        'ios_format': 'png',
        'effort': 3,
        'preset': 'photo',
        'lossless': true,
        'alpha_quality': 90,
        'sharp_yuv': true,
        'exclude': ['a.png'],
        'overrides': {
          'b.png': {'quality': 30, 'max_width': 400},
        },
      });
      expect(o.quality, 55);
      expect(o.iosQuality, 70);
      expect(o.iosFormat, 'png');
      expect(o.effort, 3);
      expect(o.preset, 'photo');
      expect(o.lossless, isTrue);
      expect(o.alphaQuality, 90);
      expect(o.sharpYuv, isTrue);
      expect(o.forAsset('a.png').enabled, isFalse);
      expect(o.forAsset('b.png').quality, 30);
      expect(o.forAsset('b.png').maxWidth, 400);
      expect(o.forAsset('c.png').quality, 55);
    });

    test('parses blur placeholder keys', () {
      final o = ImageOptimizerOptions.fromYaml({
        'blur_placeholder': true,
        'blur_size': 24,
        'blur_fade_ms': 300,
      });
      expect(o.blurPlaceholder, isTrue);
      expect(o.blurSize, 24);
      expect(o.blurFadeMs, 300);
      expect(ImageOptimizerOptions.fromYaml(null).blurPlaceholder, isFalse);
    });

    test('invalid values fall back to defaults', () {
      final o = ImageOptimizerOptions.fromYaml({
        'preset': 'nope',
        'ios_format': 'gif',
        'effort': 99,
        'quality': 500,
      });
      expect(o.preset, 'default');
      expect(o.iosFormat, 'auto');
      expect(o.effort, 6);
      expect(o.quality, 100);
    });

    test('ios_format png keeps png for opaque images', () {
      final tmp = Directory.systemTemp.createTempSync('opt_fmt_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final image = img.Image(width: 100, height: 100);
      for (var y = 0; y < 100; y++) {
        for (var x = 0; x < 100; x++) {
          image.setPixelRgb(x, y, x * 2, y * 2, 50);
        }
      }
      final f = File('${tmp.path}/a.png')
        ..writeAsBytesSync(img.encodePng(image));
      final out = ImageOptimizer.optimize(
        f,
        const ImageOptimizerOptions(iosFormat: 'png', maxWidth: 50),
        android: false,
      )!;
      expect(out.extension, '.png');
      final jpg = ImageOptimizer.optimize(
        f,
        const ImageOptimizerOptions(),
        android: false,
      )!;
      expect(jpg.extension, '.jpg');
    });

    test('lossless and preset reach cwebp', () {
      if (!ImageOptimizer.cwebpAvailable) return;
      final tmp = Directory.systemTemp.createTempSync('opt_webp_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final image = img.Image(width: 120, height: 120);
      for (var y = 0; y < 120; y++) {
        for (var x = 0; x < 120; x++) {
          image.setPixelRgb(
            x,
            y,
            (x * 7919 + y * 104729) % 256,
            (x * 31 + y * 17 + x * y) % 256,
            (x * y * 13) % 256,
          );
        }
      }
      final f = File('${tmp.path}/a.png')
        ..writeAsBytesSync(img.encodePng(image));
      final lossy = ImageOptimizer.optimize(
        f,
        const ImageOptimizerOptions(quality: 40, preset: 'photo'),
        android: true,
      )!;
      final lossless = ImageOptimizer.optimize(
        f,
        const ImageOptimizerOptions(lossless: true),
        android: true,
      )!;
      expect(lossy.extension, '.webp');
      expect(lossless.extension, '.webp');
      expect(lossy.bytes.length, lessThan(lossless.bytes.length));
    });
  });
}
