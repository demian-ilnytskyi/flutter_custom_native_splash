import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Draws a dotted line using a custom [RenderBox] that supports intrinsic
/// dimensions (unlike `LayoutBuilder`) and safely handles unbounded layout
/// constraints without throwing `Infinity or NaN toInt`.
class SafeDottedLine extends LeafRenderObjectWidget {
  const SafeDottedLine({
    super.key,
    this.direction = Axis.horizontal,
    this.alignment = WrapAlignment.center,
    this.lineLength = double.infinity,
    this.lineThickness = 1.0,
    this.dashLength = 4.0,
    this.dashColor = Colors.black,
    this.dashGapLength = 4.0,
    this.dashGapColor = Colors.transparent,
    this.dashRadius = 0.0,
    this.dashGapRadius = 0.0,
  });

  final Axis direction;
  final WrapAlignment alignment;
  final double lineLength;
  final double lineThickness;
  final double dashLength;
  final Color dashColor;
  final double dashGapLength;
  final Color dashGapColor;
  final double dashRadius;
  final double dashGapRadius;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSafeDottedLine(
        direction: direction,
        alignment: alignment,
        lineLength: lineLength,
        lineThickness: lineThickness,
        dashLength: dashLength,
        dashColor: dashColor,
        dashGapLength: dashGapLength,
        dashGapColor: dashGapColor,
        dashRadius: dashRadius,
        dashGapRadius: dashGapRadius,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    if (renderObject is! _RenderSafeDottedLine) return;
    renderObject
      ..direction = direction
      ..alignment = alignment
      ..lineLength = lineLength
      ..lineThickness = lineThickness
      ..dashLength = dashLength
      ..dashColor = dashColor
      ..dashGapLength = dashGapLength
      ..dashGapColor = dashGapColor
      ..dashRadius = dashRadius
      ..dashGapRadius = dashGapRadius;
  }
}

class _RenderSafeDottedLine extends RenderBox {
  _RenderSafeDottedLine({
    required Axis direction,
    required WrapAlignment alignment,
    required double lineLength,
    required double lineThickness,
    required double dashLength,
    required Color dashColor,
    required double dashGapLength,
    required Color dashGapColor,
    required double dashRadius,
    required double dashGapRadius,
  })  : _direction = direction,
        _alignment = alignment,
        _lineLength = lineLength,
        _lineThickness = lineThickness,
        _dashLength = dashLength,
        _dashColor = dashColor,
        _dashGapLength = dashGapLength,
        _dashGapColor = dashGapColor,
        _dashRadius = dashRadius,
        _dashGapRadius = dashGapRadius;

  Axis _direction;
  Axis get direction => _direction;
  set direction(Axis value) {
    if (_direction == value) return;
    _direction = value;
    markNeedsLayout();
  }

  WrapAlignment _alignment;
  WrapAlignment get alignment => _alignment;
  set alignment(WrapAlignment value) {
    if (_alignment == value) return;
    _alignment = value;
    markNeedsPaint();
  }

  double _lineLength;
  double get lineLength => _lineLength;
  set lineLength(double value) {
    if (_lineLength == value) return;
    _lineLength = value;
    markNeedsLayout();
  }

  double _lineThickness;
  double get lineThickness => _lineThickness;
  set lineThickness(double value) {
    if (_lineThickness == value) return;
    _lineThickness = value;
    markNeedsLayout();
  }

  double _dashLength;
  double get dashLength => _dashLength;
  set dashLength(double value) {
    if (_dashLength == value) return;
    _dashLength = value;
    markNeedsPaint();
  }

  Color _dashColor;
  Color get dashColor => _dashColor;
  set dashColor(Color value) {
    if (_dashColor == value) return;
    _dashColor = value;
    markNeedsPaint();
  }

  double _dashGapLength;
  double get dashGapLength => _dashGapLength;
  set dashGapLength(double value) {
    if (_dashGapLength == value) return;
    _dashGapLength = value;
    markNeedsPaint();
  }

  Color _dashGapColor;
  Color get dashGapColor => _dashGapColor;
  set dashGapColor(Color value) {
    if (_dashGapColor == value) return;
    _dashGapColor = value;
    markNeedsPaint();
  }

  double _dashRadius;
  double get dashRadius => _dashRadius;
  set dashRadius(double value) {
    if (_dashRadius == value) return;
    _dashRadius = value;
    markNeedsPaint();
  }

  double _dashGapRadius;
  double get dashGapRadius => _dashGapRadius;
  set dashGapRadius(double value) {
    if (_dashGapRadius == value) return;
    _dashGapRadius = value;
    markNeedsPaint();
  }

  double get _safeThickness =>
      _lineThickness.isFinite && _lineThickness > 0 ? _lineThickness : 1.0;

  double get _finiteLengthOrZero =>
      _lineLength.isFinite && _lineLength > 0 ? _lineLength : 0.0;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _direction == Axis.horizontal ? _finiteLengthOrZero : _safeThickness;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _direction == Axis.horizontal ? _finiteLengthOrZero : _safeThickness;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _direction == Axis.horizontal ? _safeThickness : _finiteLengthOrZero;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _direction == Axis.horizontal ? _safeThickness : _finiteLengthOrZero;

  Size _computeDesiredSize(BoxConstraints constraints) {
    final thickness = _safeThickness;
    final double resolvedLength;
    if (_lineLength.isFinite) {
      resolvedLength = _lineLength > 0 ? _lineLength : 0.0;
    } else if (_direction == Axis.horizontal) {
      resolvedLength = constraints.hasBoundedWidth ? constraints.maxWidth : 0.0;
    } else {
      resolvedLength =
          constraints.hasBoundedHeight ? constraints.maxHeight : 0.0;
    }
    final desired = _direction == Axis.horizontal
        ? Size(resolvedLength, thickness)
        : Size(thickness, resolvedLength);
    return constraints.constrain(desired);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _computeDesiredSize(constraints);

  @override
  void performLayout() {
    size = _computeDesiredSize(constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final totalLength =
        _direction == Axis.horizontal ? size.width : size.height;
    final thickness = _direction == Axis.horizontal ? size.height : size.width;
    if (!totalLength.isFinite || totalLength <= 0 || thickness <= 0) return;

    final safeDash =
        _dashLength.isFinite && _dashLength > 0 ? _dashLength : 4.0;
    final safeGap =
        _dashGapLength.isFinite && _dashGapLength > 0 ? _dashGapLength : 4.0;

    final dashCount = ((totalLength + safeGap) / (safeDash + safeGap)).floor();
    if (dashCount <= 0) return;

    final contentLength =
        dashCount * safeDash + math.max(0, dashCount - 1) * safeGap;
    final remaining = math.max(0.0, totalLength - contentLength);

    double startOffset = 0.0;
    double extraGap = 0.0;
    switch (_alignment) {
      case WrapAlignment.start:
        startOffset = 0.0;
      case WrapAlignment.end:
        startOffset = remaining;
      case WrapAlignment.center:
        startOffset = remaining / 2.0;
      case WrapAlignment.spaceBetween:
        extraGap = dashCount > 1 ? remaining / (dashCount - 1) : 0.0;
      case WrapAlignment.spaceAround:
        extraGap = remaining / dashCount;
        startOffset = extraGap / 2.0;
      case WrapAlignment.spaceEvenly:
        extraGap = remaining / (dashCount + 1);
        startOffset = extraGap;
    }

    final canvas = context.canvas;
    final dashPaint = Paint()..color = _dashColor;
    final drawGap = _dashGapColor.a > 0 && dashCount > 1;
    final gapPaint = drawGap ? (Paint()..color = _dashGapColor) : null;
    final dashRadius = Radius.circular(
        _dashRadius.isFinite && _dashRadius > 0 ? _dashRadius : 0.0);
    final gapRadius = Radius.circular(
      _dashGapRadius.isFinite && _dashGapRadius > 0 ? _dashGapRadius : 0.0,
    );

    var cursor = startOffset;
    final stepGap = safeGap + extraGap;
    for (var i = 0; i < dashCount; i++) {
      final dashRect = _direction == Axis.horizontal
          ? Rect.fromLTWH(offset.dx + cursor, offset.dy, safeDash, thickness)
          : Rect.fromLTWH(offset.dx, offset.dy + cursor, thickness, safeDash);
      if (dashRadius == Radius.zero) {
        canvas.drawRect(dashRect, dashPaint);
      } else {
        canvas.drawRRect(
            RRect.fromRectAndRadius(dashRect, dashRadius), dashPaint);
      }
      cursor += safeDash;

      if (drawGap && i < dashCount - 1 && stepGap > 0) {
        final gapRect = _direction == Axis.horizontal
            ? Rect.fromLTWH(offset.dx + cursor, offset.dy, stepGap, thickness)
            : Rect.fromLTWH(offset.dx, offset.dy + cursor, thickness, stepGap);
        if (gapRadius == Radius.zero) {
          canvas.drawRect(gapRect, gapPaint!);
        } else {
          canvas.drawRRect(
              RRect.fromRectAndRadius(gapRect, gapRadius), gapPaint!);
        }
      }
      cursor += stepGap;
    }
  }
}
