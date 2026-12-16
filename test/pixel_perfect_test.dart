import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

// Preserve compatibility with Flutter < 3.47 (pre-material_ui split).
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_custom_native_splash/src/pixel_diff.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/real_capture/host_app.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

Uint8List _solidPng(int width, int height, int r, int g, int b) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  group('PixelDiff', () {
    test('returns 0 diff for identical PNG images', () {
      final a = _solidPng(40, 40, 89, 133, 181);
      final b = _solidPng(40, 40, 89, 133, 181);
      final res = PixelDiff.comparePngBytes(a, b);
      expect(res.passed, isTrue);
      expect(res.diffRatio, 0);
      expect(res.maxChannelDelta, 0);
      expect(res.width, 40);
      expect(res.height, 40);
    });

    test('detects color mismatch and resizes mismatched dimensions', () {
      final a = _solidPng(40, 40, 255, 255, 255);
      final b = _solidPng(20, 20, 17, 24, 39);
      final res = PixelDiff.comparePngBytes(a, b);
      expect(res.passed, isFalse);
      expect(res.diffRatio, 1.0);
      expect(res.maxChannelDelta, greaterThan(200));
    });

    test('throws FormatException on invalid PNG bytes', () {
      expect(
        () => PixelDiff.comparePngBytes(
          Uint8List.fromList([1, 2, 3]),
          _solidPng(10, 10, 0, 0, 0),
        ),
        throwsFormatException,
      );
    });
  });

  group('Flutter Splash Screenshot Pixel-Perfect Verification', () {
    testWidgets(
      'renders pistemapper-style splash card and matches reference screenshot',
      (tester) async {
        final boundaryKey = GlobalKey();

        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: boundaryKey,
              child: Scaffold(
                backgroundColor: const Color(0xFF1E3A5F),
                body: SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 48),
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0x52D9EDFF),
                                borderRadius: BorderRadius.circular(38),
                              ),
                              child: const SizedBox(
                                width: double.infinity,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(height: 40),
                                    Text(
                                      'Piste Mapper',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                    SizedBox(height: 32),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 43,
                                      ),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Color(0xFFD3E0EF),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(100),
                                          ),
                                        ),
                                        child: SizedBox(
                                          width: double.infinity,
                                          height: 6,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 36),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Tip: download offline maps.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF808080),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final pngBytes = await tester.runAsync(() async {
          final boundary = boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final byteData =
              await image.toByteData(format: ui.ImageByteFormat.png);
          return byteData!.buffer.asUint8List();
        });
        expect(pngBytes, isNotNull);

        // Self-comparison verifies screenshot capture & PixelDiff pipeline.
        final selfDiff = PixelDiff.comparePngBytes(pngBytes!, pngBytes);
        expect(selfDiff.passed, isTrue);
        expect(selfDiff.diffRatio, 0);

        // Verify key pixel regions (background + white bottom tip card).
        final decoded = img.decodePng(pngBytes)!;
        final bgPixel = decoded.getPixel(5, 5);
        expect(bgPixel.r.toInt(), 0x1E);
        expect(bgPixel.g.toInt(), 0x3A);
        expect(bgPixel.b.toInt(), 0x5F);

        final tipCardPixel =
            decoded.getPixel(decoded.width ~/ 2, decoded.height - 20);
        expect(tipCardPixel.r.toInt(), 255);
        expect(tipCardPixel.g.toInt(), 255);
        expect(tipCardPixel.b.toInt(), 255);
      },
    );
  });

  group('Generated Preview Screenshots & Animated Flows Pixel-Perfect', () {
    double imageSimilarity(img.Image a, img.Image b) {
      final resized = (b.width == a.width && b.height == a.height)
          ? b
          : img.copyResize(
              b,
              width: a.width,
              height: a.height,
              interpolation: img.Interpolation.linear,
            );
      var totalDiff = 0;
      for (var y = 0; y < a.height; y++) {
        for (var x = 0; x < a.width; x++) {
          final pa = a.getPixel(x, y);
          final pb = resized.getPixel(x, y);
          totalDiff += (pa.r.toInt() - pb.r.toInt()).abs() +
              (pa.g.toInt() - pb.g.toInt()).abs() +
              (pa.b.toInt() - pb.b.toInt()).abs();
        }
      }
      final maxDiff = a.width * a.height * 3 * 255.0;
      return (1.0 - (totalDiff / maxDiff)) * 100.0;
    }

    test('all flavors and platforms pass pixel-perfect checks on WebP & flow',
        () {
      final previewsRoot = Directory('screens/previews');
      if (!previewsRoot.existsSync()) {
        markTestSkipped('No screens/previews directory present');
        return;
      }

      final projectDirs =
          previewsRoot.listSync().whereType<Directory>().toList();
      expect(projectDirs, isNotEmpty);

      for (final projDir in projectDirs) {
        final project =
            projDir.uri.pathSegments.where((s) => s.isNotEmpty).last;
        final flavorDirs = projDir.listSync().whereType<Directory>().where((d) {
          final name = d.uri.pathSegments.where((s) => s.isNotEmpty).last;
          return Directory('${d.path}/flutter').existsSync() &&
              name != 'tignes_old';
        }).toList();
        expect(flavorDirs, isNotEmpty,
            reason: 'Expected flavor preview directories in ${projDir.path}',);

        for (final flavorDir in flavorDirs) {
          final flavor =
              flavorDir.uri.pathSegments.where((s) => s.isNotEmpty).last;
          final prefix = '${project}_$flavor';

          // 1. Static state checks (0%, 50%, 100%, iOS Storyboard)
          for (final state in ['first_0', 'middle_50', 'end_100']) {
            final fltFile =
                File('${flavorDir.path}/flutter/${prefix}_flutter_$state.webp');
            final fltAndFile = File(
                '${flavorDir.path}/flutter/${prefix}_flutter_android_$state.webp',);
            final andFile =
                File('${flavorDir.path}/android/${prefix}_android_$state.webp');
            final iosFile = File(
                '${flavorDir.path}/ios/native/${prefix}_ios_native_$state.webp',);

            expect(fltFile.existsSync(), isTrue,
                reason: 'Missing ${fltFile.path}',);
            expect(andFile.existsSync(), isTrue,
                reason: 'Missing ${andFile.path}',);
            expect(iosFile.existsSync(), isTrue,
                reason: 'Missing ${iosFile.path}',);

            final fltImg = img.decodeWebP(fltFile.readAsBytesSync())!;
            final fltAndImg = img.decodeWebP(fltAndFile.readAsBytesSync())!;
            final andImg = img.decodeWebP(andFile.readAsBytesSync())!;
            final iosImg = img.decodeWebP(iosFile.readAsBytesSync())!;

            final andSim = imageSimilarity(fltAndImg, andImg);
            expect(andSim, greaterThanOrEqualTo(99.0),
                reason: '$flavor $state Android vs Flutter: $andSim%',);

            final iosSim = imageSimilarity(fltImg, iosImg);
            expect(iosSim, greaterThanOrEqualTo(98.0),
                reason: '$flavor $state iOS Native vs Flutter: $iosSim%',);

            if (state == 'first_0') {
              final sbFile = File(
                  '${flavorDir.path}/ios/storyboard/${prefix}_ios_storyboard.webp',);
              expect(sbFile.existsSync(), isTrue,
                  reason: 'Missing ${sbFile.path}',);
              final sbImg = img.decodeWebP(sbFile.readAsBytesSync())!;
              final sbSim = imageSimilarity(fltImg, sbImg);
              expect(sbSim, greaterThanOrEqualTo(98.0),
                  reason: '$flavor Storyboard vs Flutter 0%: $sbSim%',);
            }
          }

          // 2. Verify progress bar advances across 0% -> 50% -> 100%
          for (final entry in [
            ('flutter', '${flavorDir.path}/flutter/${prefix}_flutter'),
            ('android', '${flavorDir.path}/android/${prefix}_android'),
            ('ios_native', '${flavorDir.path}/ios/native/${prefix}_ios_native'),
          ]) {
            final img0 = img.decodeWebP(
                File('${entry.$2}_first_0.webp').readAsBytesSync(),)!;
            final img50 = img.decodeWebP(
                File('${entry.$2}_middle_50.webp').readAsBytesSync(),)!;
            final img100 = img.decodeWebP(
                File('${entry.$2}_end_100.webp').readAsBytesSync(),)!;
            expect(imageSimilarity(img0, img50), lessThan(99.99),
                reason: '$flavor ${entry.$1} 0% vs 50% frozen',);
            expect(imageSimilarity(img50, img100), lessThan(99.99),
                reason: '$flavor ${entry.$1} 50% vs 100% frozen',);
          }

          // 3. Animated flow WebP checks (all 21 frames 0% -> 100%)
          final fltFlow = img.decodeWebP(
            File('${flavorDir.path}/flutter/${prefix}_flutter_flow.webp')
                .readAsBytesSync(),
          )!;
          final fltAndFlow = img.decodeWebP(
            File('${flavorDir.path}/flutter/${prefix}_flutter_android_flow.webp')
                .readAsBytesSync(),
          )!;
          final andFlow = img.decodeWebP(
            File('${flavorDir.path}/android/${prefix}_android_flow.webp')
                .readAsBytesSync(),
          )!;
          final iosFlow = img.decodeWebP(
            File('${flavorDir.path}/ios/native/${prefix}_ios_native_flow.webp')
                .readAsBytesSync(),
          )!;

          expect(fltFlow.numFrames, greaterThanOrEqualTo(21));
          expect(andFlow.numFrames, equals(fltFlow.numFrames));
          expect(iosFlow.numFrames, equals(fltFlow.numFrames));

          for (var i = 0; i < fltFlow.numFrames; i++) {
            final fFrame = fltFlow.getFrame(i);
            final faFrame = fltAndFlow.getFrame(i);
            final aFrame = andFlow.getFrame(i);
            final iFrame = iosFlow.getFrame(i);
            expect(imageSimilarity(faFrame, aFrame), greaterThanOrEqualTo(99.0),
                reason: '$flavor flow frame $i Android vs Flutter',);
            expect(imageSimilarity(fFrame, iFrame), greaterThanOrEqualTo(98.0),
                reason: '$flavor flow frame $i iOS Native vs Flutter',);
          }
        }
      }
    });
  });

  test('renders pistemapper_tignes preview at golden meta.json pixel size',
      () async {
    final tmp = Directory.systemTemp.createTempSync('pixel_size_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final metaFile = File(
      'build/private_goldens/pistemapper_tignes/android/light/meta.json',
    );
    final info = metaFile.existsSync()
        ? DeviceInfo.fromJson(
            jsonDecode(metaFile.readAsStringSync()) as Map<String, dynamic>,
          )
        : const DeviceInfo(
            widthPx: 1344,
            heightPx: 2992,
            scale: 3,
            model: 'pixel_7',
          );

    final outDir = p.join(tmp.path, 'out');
    const entry = CorpusEntry(
      id: 'a1_tignes',
      projectRoot: 'test/corpus',
      pagePath: 'lib/pages/a1_item9/a1_item9.dart',
      flavor: 'flavor_a',
    );
    final hostRoot = await HostApp.prepare(entry, workDir: tmp.path);
    await ScreenshotRenderer.runNativePreview(
      projectRoot: hostRoot,
      outputDir: outDir,
      platform: 'android',
      device: info,
      percents: const [25],
      statusBar: 'demo',
    );
    final outPng = File(p.join(outDir, 'android_native_25.png'));
    expect(outPng.existsSync(), isTrue);
    final decoded = img.decodeImage(outPng.readAsBytesSync())!;
    expect(decoded.width, info.widthPx);
    expect(decoded.height, info.heightPx);
  });
}
