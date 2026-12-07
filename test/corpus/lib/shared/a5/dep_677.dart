import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Keeps [PenOptionsBloc], [ShapeOptionsBloc], and [SheetSelectorBloc] palette
/// and tool selection state in sync (mirrors the settings-tab wiring).
///
/// Used wherever those blocs are provided together (e.g. settings, calendar palette UI).
class PaletteSheetPenOptionsShapeSyncListeners extends StatelessWidget {
  const PaletteSheetPenOptionsShapeSyncListeners({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SheetSelectorBloc, SheetSelectorState>(
          listenWhen: (previous, current) =>
              previous.activePaletteId != current.activePaletteId ||
              !listEquals(previous.palettes, current.palettes),
          listener: (context, state) {
            context.read<PenOptionsBloc>().add(
                  PenOptionsEvent.initializePalettes(
                    palettes: state.palettes,
                    activePaletteId: state.activePaletteId,
                    selectedColor: state.selectedPenColor,
                    selectedColorIndex: state.selectedPenColorIndex,
                    thickness: state.selectedPenThickness,
                    selectedFigure: state.selectedPenFigure,
                  ),
                );
            context.read<ShapeOptionsBloc>().add(
                  ShapeOptionsEvent.initializePalettes(
                    palettes: state.palettes,
                    activePaletteId: state.activePaletteId,
                    selectedColor: state.selectedShapeFillColor,
                    selectedColorIndex: state.selectedShapeFillColorIndex,
                    selectedBorderColor: state.selectedShapeBorderColor,
                    selectedBorderColorIndex:
                        state.selectedShapeBorderColorIndex,
                    selectedShape: state.selectedShapeType,
                  ),
                );
          },
        ),
        BlocListener<PenOptionsBloc, PenOptionsState>(
          listenWhen: (previous, current) =>
              previous.activePaletteId != current.activePaletteId ||
              !listEquals(previous.palettes, current.palettes) ||
              previous.selectedColor != current.selectedColor ||
              previous.selectedColorIndex != current.selectedColorIndex ||
              previous.thickness != current.thickness ||
              previous.selectedFigure != current.selectedFigure,
          listener: (context, state) {
            context.read<SheetSelectorBloc>().add(
                  SheetSelectorEvent.updatePalettes(
                    palettes: state.palettes,
                    activePaletteId: state.activePaletteId,
                    selectedPenColor: state.selectedColor,
                    selectedPenColorIndex: state.selectedColorIndex,
                    selectedPenThickness: state.thickness,
                    selectedPenFigure: state.selectedFigure,
                  ),
                );
            context.read<ShapeOptionsBloc>().add(
                  ShapeOptionsEvent.initializePalettes(
                    palettes: state.palettes,
                    activePaletteId: state.activePaletteId,
                  ),
                );
          },
        ),
        BlocListener<ShapeOptionsBloc, ShapeOptionsState>(
          listenWhen: (previous, current) =>
              previous.selectedColor != current.selectedColor ||
              previous.selectedColorIndex != current.selectedColorIndex ||
              previous.selectedBorderColor != current.selectedBorderColor ||
              previous.selectedBorderColorIndex !=
                  current.selectedBorderColorIndex ||
              previous.selectedShape != current.selectedShape,
          listener: (context, state) {
            final penState = context.read<PenOptionsBloc>().state;
            context.read<SheetSelectorBloc>().add(
                  SheetSelectorEvent.updatePalettes(
                    palettes: state.palettes,
                    activePaletteId: state.activePaletteId,
                    selectedPenColor: penState.selectedColor,
                    selectedPenColorIndex: penState.selectedColorIndex,
                    selectedPenThickness: penState.thickness,
                    selectedPenFigure: penState.selectedFigure,
                    selectedShapeFillColor: state.selectedColor,
                    selectedShapeFillColorIndex: state.selectedColorIndex,
                    selectedShapeBorderColor: state.selectedBorderColor,
                    selectedShapeBorderColorIndex:
                        state.selectedBorderColorIndex,
                    selectedShapeType: state.selectedShape,
                  ),
                );
          },
        ),
      ],
      child: child,
    );
  }
}
