import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SheetSelectorDragGhost extends StatelessWidget {
  const SheetSelectorDragGhost({
    required this.layerKey,
    required this.scrollContentKey,
    super.key,
  });

  final GlobalKey layerKey;
  final GlobalKey scrollContentKey;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SheetSelectorBloc, SheetSelectorState>(
      buildWhen: (previous, current) =>
          previous.dragSourceSheetId != current.dragSourceSheetId ||
          previous.dragLocalPosition != current.dragLocalPosition ||
          previous.dragAnchorOffset != current.dragAnchorOffset,
      builder: (context, state) {
        final sheetId = state.dragSourceSheetId;
        final localPosition = state.dragLocalPosition;
        final anchorOffset = state.dragAnchorOffset;
        if (sheetId == null || localPosition == null || anchorOffset == null) {
          return const SizedBox.shrink();
        }

        final sheet =
            state.sheets.where((entry) => entry.id == sheetId).firstOrNull;
        if (sheet == null) return const SizedBox.shrink();

        final scrollBox =
            scrollContentKey.currentContext?.findRenderObject() as RenderBox?;
        final layerBox =
            layerKey.currentContext?.findRenderObject() as RenderBox?;
        final topLeft = DashboardWidgetLayoutUtils.mapLocalBetweenBoxes(
          fromBox: scrollBox,
          toBox: layerBox,
          localInFrom: DashboardWidgetLayoutUtils.dragGhostLocalPosition(
            localPointerPosition: localPosition,
            pointerAnchorInSlot: anchorOffset,
          ),
        );
        if (topLeft == null) return const SizedBox.shrink();

        return Align(
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: topLeft,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              color: context.appThemeExt.surfaceCard,
              child: SheetCard(sheet: sheet, isHighlighted: true),
            ),
          ),
        );
      },
    );
  }
}
