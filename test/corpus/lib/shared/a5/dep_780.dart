import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Rounded corner bracket for widget resize via pointer drag.
class DashboardWidgetSlotResizeHandle extends StatelessWidget {
  const DashboardWidgetSlotResizeHandle({
    required this.corner,
    this.onPanStart,
    this.onPanUpdate,
    this.onPanEnd,
    super.key,
  });

  final DashboardWidgetResizeCorner corner;
  final void Function(Offset globalPosition)? onPanStart;
  final void Function(Offset globalPosition)? onPanUpdate;
  final VoidCallback? onPanEnd;

  static const _visualSize = 32.0;
  static const _hitSize = 44.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    final alignment = switch (corner) {
      DashboardWidgetResizeCorner.bottomRight => Alignment.bottomRight,
      DashboardWidgetResizeCorner.topLeft => Alignment.topLeft,
    };

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: onPanStart == null
          ? null
          : (event) => onPanStart!(event.position),
      onPointerMove: onPanUpdate == null
          ? null
          : (event) => onPanUpdate!(event.position),
      onPointerUp: onPanEnd == null ? null : (_) => onPanEnd!(),
      onPointerCancel: onPanEnd == null ? null : (_) => onPanEnd!(),
      child: SizedBox(
        width: _hitSize,
        height: _hitSize,
        child: Align(
          alignment: alignment,
          child: SizedBox(
            width: _visualSize,
            height: _visualSize,
            child: CustomPaint(
              painter: WidgetSlotCornerBracketPainter(
                color: theme.mainText2,
                strokeWidth: 2.5,
                cornerRadius: DashboardConstants.widgetSlotBorderRadius,
                corner: corner,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
