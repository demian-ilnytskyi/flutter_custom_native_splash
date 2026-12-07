import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ShapeOptionsBloc extends SafeBloc<ShapeOptionsEvent, ShapeOptionsState> {
  ShapeOptionsBloc() : super(const ShapeOptionsState()) {
    on<_SelectShape>(_onSelectShape);
    on<_SelectColor>(_onSelectColor);
    on<_SelectBorderColor>(_onSelectBorderColor);
    on<_UpdateThickness>(_onUpdateThickness);
    on<_SelectPalette>(_onSelectPalette);
    on<_InitializePalettes>(_onInitializePalettes);
  }

  void _onSelectShape(_SelectShape event, Emitter<ShapeOptionsState> emit) {
    emit(state.copyWith(selectedShape: event.shape));
  }

  void _onSelectColor(_SelectColor event, Emitter<ShapeOptionsState> emit) {
    final colorIndex = state.activePalette.colors.indexWhere(
      (color) => color == event.color,
    );
    emit(
      state.copyWith(
        selectedColor: event.color,
        selectedColorIndex: colorIndex >= 0 ? colorIndex : null,
      ),
    );
  }

  void _onSelectBorderColor(
    _SelectBorderColor event,
    Emitter<ShapeOptionsState> emit,
  ) {
    final colorIndex = state.activePalette.colors.indexWhere(
      (color) => color == event.color,
    );
    emit(
      state.copyWith(
        selectedBorderColor: event.color,
        selectedBorderColorIndex: colorIndex >= 0 ? colorIndex : null,
      ),
    );
  }

  void _onUpdateThickness(
    _UpdateThickness event,
    Emitter<ShapeOptionsState> emit,
  ) {
    emit(state.copyWith(thickness: event.thickness));
  }

  void _onSelectPalette(_SelectPalette event, Emitter<ShapeOptionsState> emit) {
    emit(state.copyWith(activePaletteId: event.paletteId));
  }

  void _onInitializePalettes(
    _InitializePalettes event,
    Emitter<ShapeOptionsState> emit,
  ) {
    if (event.palettes.isEmpty) return;
    final activePaletteId = DashboardPaletteUtils.resolveActivePaletteId(
      requestedPaletteId: event.activePaletteId ?? state.activePaletteId,
      palettes: event.palettes,
    );
    emit(
      state.copyWith(
        palettes: event.palettes,
        activePaletteId: activePaletteId,
        selectedColor: event.selectedColor ?? state.selectedColor,
        selectedColorIndex:
            event.selectedColorIndex ?? state.selectedColorIndex,
        selectedBorderColor:
            event.selectedBorderColor ?? state.selectedBorderColor,
        selectedBorderColorIndex:
            event.selectedBorderColorIndex ?? state.selectedBorderColorIndex,
        selectedShape: event.selectedShape ?? state.selectedShape,
      ),
    );
  }
}
