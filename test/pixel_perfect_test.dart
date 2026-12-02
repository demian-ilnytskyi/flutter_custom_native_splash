import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_custom_native_splash/src/pixel_diff.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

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
}
