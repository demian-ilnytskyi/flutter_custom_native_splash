import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Drag preview painted above the dashboard canvas (layer 2 in [DashboardBody]).
class DashboardWidgetDragGhost extends StatelessWidget {
  const DashboardWidgetDragGhost({super.key});

  @override
  Widget build(BuildContext context) {
    final layoutKeys = DashboardWidgetLayoutKeys.of(context);

    return BlocBuilder<DashboardWidgetsBloc, DashboardWidgetsState>(
      buildWhen: (previous, current) =>
          previous.dragSourceSlotIndex != current.dragSourceSlotIndex ||
          previous.dragLocalPosition != current.dragLocalPosition ||
          previous.dragAnchorOffset != current.dragAnchorOffset,
      builder: (context, state) {
        final sourceIndex = state.dragSourceSlotIndex;
        final localPosition = state.dragLocalPosition;
        final anchorOffset = state.dragAnchorOffset;
        if (sourceIndex == null ||
            localPosition == null ||
            anchorOffset == null) {
          return const SizedBox.shrink();
        }

        final gridBox =
            layoutKeys.gridKey.currentContext?.findRenderObject() as RenderBox?;
        final layerBox =
            layoutKeys.layerKey.currentContext?.findRenderObject()
                as RenderBox?;
        final topLeft = DashboardWidgetLayoutUtils.mapLocalBetweenBoxes(
          fromBox: gridBox,
          toBox: layerBox,
          localInFrom: DashboardWidgetLayoutUtils.dragGhostLocalPosition(
            localPointerPosition: localPosition,
            pointerAnchorInSlot: anchorOffset,
          ),
        );
        if (topLeft == null) return const SizedBox.shrink();

        final slot = DashboardWidgetLayoutUtils.layoutSlots(
          state.slots,
        ).firstWhere((cell) => cell.slotIndex == sourceIndex).slot;
        final theme = context.appThemeExt;

        return Align(
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: topLeft,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(
                DashboardConstants.widgetSlotBorderRadius,
              ),
              color: theme.surfaceCard,
              child: DashboardWidgetSlotTile.fromSlot(slot: slot),
            ),
          ),
        );
      },
    );
  }
}
