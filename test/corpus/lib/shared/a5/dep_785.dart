import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonizerWidget extends StatelessWidget {
  const SkeletonizerWidget({
    required this.child,
    super.key,
    this.isSliver = false,
    this.loadingColor,
    this.isLoading = true,
  });

  final Widget child;
  final bool isSliver;
  final Color? loadingColor;
  final bool isLoading;

  static final _highlightCache = <Color, Color>{};

  @override
  Widget build(BuildContext context) {
    final baseColor = loadingColor ?? appTheme.gray_300;

    final highlightColor = _highlightCache.putIfAbsent(
      baseColor,
      () => _calculateHighlight(
        baseColor,
        Theme.of(context).brightness == Brightness.dark,
      ),
    );

    final effect = ShimmerEffect(
      baseColor: baseColor,
      highlightColor: highlightColor,
      duration: const Duration(milliseconds: 1200),
    );

    if (isSliver) {
      return RepaintBoundary(
        child: SliverSkeletonizer(
          enabled: isLoading,
          effect: effect,
          child: child,
        ),
      );
    } else {
      return RepaintBoundary(
        child: Skeletonizer(enabled: isLoading, effect: effect, child: child),
      );
    }
  }

  Color _calculateHighlight(Color color, bool isDark) {
    final hsl = HSLColor.fromColor(color);

    // Near-white detection (fixes white shimmer issue only)
    final isNearWhite = hsl.lightness > 0.97;

    if (isDark) {
      // Dark theme → always brighten
      return _lighten(color, 0.12);
    }

    if (isNearWhite) {
      // White / almost white → slightly darken
      return hsl
          .withLightness((hsl.lightness - 0.04).clamp(0.0, 1.0))
          .toColor();
    }

    // Default (this keeps F3F3F3 looking LIGHT)
    return _lighten(color, 0.18);
  }

  Color _lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }
}
