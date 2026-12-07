import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_745.dart';
import 'dep_753.dart';
import 'dep_754.dart';
import 'dep_771.dart';
import 'dep_772.dart';

/// Full-screen widget picker overlay (covers nav bar + dashboard).
class WidgetSelectionOverlay extends StatelessWidget {
  const WidgetSelectionOverlay({super.key});

  void _dismissSelection(BuildContext context) {
    context.read<DashboardWidgetsBloc>().add(
      const DashboardWidgetsEvent.clearTargetSlot(),
    );
    context.read<WidgetsSidebarCubit>().dismissSelection();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<WidgetsSidebarCubit, WidgetsSidebarState, bool>(
      selector: (state) => state.isSelectionOpen,
      builder: (context, isOpen) {
        final sidebarWidth =
            DashboardWidgetLayoutUtils.resolveWidgetSelectionSidebarWidth(
              context,
            );

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: DimOverlay(
                visible: isOpen,
                onTap: () => _dismissSelection(context),
                opacity: 0.3,
              ),
            ),
            IgnorePointer(
              ignoring: !isOpen,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ClipRect(
                  child: AnimatedSlide(
                    offset: isOpen ? Offset.zero : const Offset(-1, 0),
                    duration: DashboardConstants.widgetSidebarAnimationDuration,
                    curve: DashboardConstants.widgetSidebarAnimationCurve,
                    child: SizedBox(
                      width: sidebarWidth,
                      height: double.infinity,
                      child: const WidgetSelectionSidebar(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
