import 'package:flutter/material.dart';
import 'empty_stub.dart';

/// Shared chrome for calendar / tasks right-hand detail panels (matches event &
/// create panels).
class SidePanelDecorator extends StatelessWidget {
  const SidePanelDecorator({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.appThemeExt.surfaceCard,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(-4, 0),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
