import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Result of comparing two PNG screenshots pixel-by-pixel.
class PixelDiffResult {
  const PixelDiffResult({
    required this.diffRatio,
    required this.maxChannelDelta,
    required this.width,
    required this.height,
    required this.passed,
  });

  /// Fraction of pixels exceeding [PixelDiff.defaultChannelTolerance].
  final double diffRatio;

  /// Maximum per-channel absolute difference (`0`..`255`) observed.
  final int maxChannelDelta;

  /// Width of the compared image.
  final int width;

  /// Height of the compared image.
  final int height;

  /// Whether [diffRatio] is within the allowed threshold.
  final bool passed;
}

/// Compares Flutter and native iOS/Android splash screenshots for pixel accuracy.
abstract final class PixelDiff {
  /// Default per-channel delta allowed for anti-aliasing / font smoothing.
  static const int defaultChannelTolerance = 8;

  static PixelDiffResult comparePngBytes(
    Uint8List expectedPng,
    Uint8List actualPng, {
    double maxDiffRatio = 0.02,
    int channelTolerance = defaultChannelTolerance,
  }) {
    final expected = img.decodePng(expectedPng);
    final actualRaw = img.decodePng(actualPng);
    if (expected == null || actualRaw == null) {
      throw const FormatException('Failed to decode PNG screenshot bytes.');
    }

    final actual =
        actualRaw.width == expected.width && actualRaw.height == expected.height
            ? actualRaw
            : img.copyResize(
                actualRaw,
                width: expected.width,
                height: expected.height,
              );

    var diffPixels = 0;
    var maxDelta = 0;
    final total = expected.width * expected.height;

    for (var y = 0; y < expected.height; y++) {
      for (var x = 0; x < expected.width; x++) {
        final p1 = expected.getPixel(x, y);
        final p2 = actual.getPixel(x, y);
        final dr = (p1.r.toInt() - p2.r.toInt()).abs();
        final dg = (p1.g.toInt() - p2.g.toInt()).abs();
        final db = (p1.b.toInt() - p2.b.toInt()).abs();
        final delta = math.max(dr, math.max(dg, db));
        if (delta > maxDelta) maxDelta = delta;
        if (delta > channelTolerance) diffPixels++;
      }
    }

    final ratio = total == 0 ? 0.0 : diffPixels / total;
    return PixelDiffResult(
      diffRatio: ratio,
      maxChannelDelta: maxDelta,
      width: expected.width,
      height: expected.height,
      passed: ratio <= maxDiffRatio,
    );
  }
}
