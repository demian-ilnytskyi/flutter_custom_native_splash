import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Hides the soft keyboard when the user taps outside **all** text inputs in this
/// panel (buttons, pickers, popovers, scroll chrome, etc.).
///
/// Switching focus from one [TextField] to another does **not** call [unfocus],
/// so the keyboard does not briefly close and reopen.
class DismissKeyboardOnPanelPointer extends StatelessWidget {
  const DismissKeyboardOnPanelPointer({
    required this.child,
    super.key,
  });

  final Widget child;

  static bool _globalPositionHitsEditableInSubtree(
    BuildContext context,
    Offset globalPosition,
  ) {
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.hasSize) return false;
    final local = ro.globalToLocal(globalPosition);
    if (!(Offset.zero & ro.size).contains(local)) return false;

    final result = BoxHitTestResult();
    if (!ro.hitTest(result, position: local)) return false;
    for (final entry in result.path) {
      if (entry.target is RenderEditable) return true;
    }
    return false;
  }

  void _maybeUnfocus(BuildContext context, PointerDownEvent event) {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || !focus.hasFocus) return;

    if (_globalPositionHitsEditableInSubtree(context, event.position)) return;

    focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (PointerDownEvent e) => _maybeUnfocus(context, e),
      child: child,
    );
  }
}
