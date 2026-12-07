import 'package:flutter/material.dart';
import 'empty_stub.dart';

/// Full-height sidebar that slides in/out from the left or right edge.
class DashboardSlideSidebarSlot extends StatelessWidget {
  const DashboardSlideSidebarSlot({
    required this.isOpen,
    required this.width,
    required this.child,
    this.fromLeft = false,
    super.key,
  });

  final bool isOpen;
  final double width;
  final bool fromLeft;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const duration = DashboardConstants.widgetSidebarAnimationDuration;
    const curve = DashboardConstants.widgetSidebarAnimationCurve;

    return Positioned(
      top: 0,
      bottom: 0,
      left: fromLeft ? 0 : null,
      right: fromLeft ? null : 0,
      width: width,
      child: ClipRect(
        child: AnimatedSlide(
          offset: isOpen ? Offset.zero : Offset(fromLeft ? -1 : 1, 0),
          duration: duration,
          curve: curve,
          child: child,
        ),
      ),
    );
  }
}
