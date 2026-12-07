import 'package:flutter/material.dart';
import 'dep_684.dart';

class DashboardDottedBackground extends StatelessWidget {
  const DashboardDottedBackground({
    this.visibleRect,
    this.dotRadius = 2,
    this.spacing = 24,
    this.scale = 1,
    this.child,
    super.key,
  });

  final Rect? visibleRect;
  final double dotRadius;
  final double spacing;

  /// Multiplies [dotRadius]/[spacing] so chrome outside the zoomable canvas
  /// (nav rail, widgets sidebar) can match the canvas's current zoom level.
  final double scale;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final painter = CustomPaint(
      painter: _DottedBackgroundPainter(
        dotColor: context.appThemeExt.canvasDot,
        visibleRect: visibleRect,
        dotRadius: dotRadius * scale,
        spacing: spacing * scale,
      ),
      child: child,
    );
    return child == null ? IgnorePointer(child: painter) : painter;
  }
}

class _DottedBackgroundPainter extends CustomPainter {
  _DottedBackgroundPainter({
    required this.dotColor,
    required this.dotRadius,
    required this.spacing,
    this.visibleRect,
  });

  final Color dotColor;
  final Rect? visibleRect;
  final double dotRadius;
  final double spacing;
  static const double _maxWindow = 4000;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()
      ..color = dotColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    final canvasBounds = Offset.zero & size;
    final clipBounds = canvas.getLocalClipBounds();

    Rect window;
    if (visibleRect != null && visibleRect!.isFinite && !visibleRect!.isEmpty) {
      window = visibleRect!;
    } else if (clipBounds.isFinite &&
        !clipBounds.isEmpty &&
        clipBounds.width <= _maxWindow &&
        clipBounds.height <= _maxWindow) {
      window = clipBounds;
    } else {
      final center = clipBounds.isFinite && !clipBounds.isEmpty
          ? clipBounds.center
          : canvasBounds.center;
      window = Rect.fromCenter(
        center: center,
        width: _maxWindow,
        height: _maxWindow,
      );
    }

    final visible = window.intersect(canvasBounds);
    if (visible.isEmpty || !visible.isFinite) return;

    final startX = (visible.left / spacing).floor() * spacing;
    final endX = (visible.right / spacing).ceil() * spacing;
    final startY = (visible.top / spacing).floor() * spacing;
    final endY = (visible.bottom / spacing).ceil() * spacing;

    for (var x = startX; x <= endX; x += spacing) {
      for (var y = startY; y <= endY; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedBackgroundPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor ||
      oldDelegate.visibleRect != visibleRect ||
      oldDelegate.dotRadius != dotRadius ||
      oldDelegate.spacing != spacing;
}
