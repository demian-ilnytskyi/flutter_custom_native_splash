import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonizerWidget extends StatelessWidget {
  const SkeletonizerWidget({
    required this.child,
    this.isLoading = true,
    super.key,
    this.isSliver = false,
    this.loadingColor,
  });

  final Widget child;
  final bool isLoading;
  final bool isSliver;
  final Color? loadingColor;

  @override
  Widget build(BuildContext context) {
    final baseColor = loadingColor ?? context.customTheme.fieldFill;

    final highlightColor = _skeletonHighlight(
      baseColor,
      Theme.of(context).brightness == Brightness.dark,
    );

    final effect = ShimmerEffect(
      baseColor: baseColor,
      highlightColor: highlightColor,
      duration: const Duration(milliseconds: 1200),
    );

    return isSliver
        ? SliverSkeletonizer(
            enabled: isLoading,
            effect: effect,
            child: child,
          )
        : Skeletonizer(
            enabled: isLoading,
            effect: effect,
            child: child,
          );
  }

  Color _skeletonHighlight(Color color, bool isDark) {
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
