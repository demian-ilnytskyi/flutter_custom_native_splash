import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:uuid/uuid.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class PenOptionsBloc extends SafeBloc<PenOptionsEvent, PenOptionsState> {
  PenOptionsBloc() : super(const PenOptionsState()) {
    on<_SelectFigure>(_onSelectFigure);
    on<_SelectColor>(_onSelectColor);
    on<_UpdateThickness>(_onUpdateThickness);
    on<_SelectPalette>(_onSelectPalette);
    on<_StartPaletteSelectionSession>(_onStartPaletteSelectionSession);
    on<_SelectPendingPalette>(_onSelectPendingPalette);
    on<_ApplyPendingPaletteSelection>(_onApplyPendingPaletteSelection);
    on<_ReorderPalettes>(_onReorderPalettes);
    on<_CreatePalette>(_onCreatePalette);
    on<_DuplicatePalette>(_onDuplicatePalette);
    on<_RenamePalette>(_onRenamePalette);
    on<_DeletePalette>(_onDeletePalette);
    on<_InitializePalettes>(_onInitializePalettes);
    on<_ToggleEditPalette>(_onToggleEditPalette);
    on<_UpdateEditingPaletteName>(_onUpdateEditingPaletteName);
    on<_InitPickerColor>(_onInitPickerColor);
    on<_UpdatePickerColor>(_onUpdatePickerColor);
    on<_UpdatePickerHSV>(_onUpdatePickerHSV);
    on<_UpdatePaletteColor>(_onUpdatePaletteColor);
  }

  final uuid = const Uuid();

  void _onInitPickerColor(
    _InitPickerColor event,
    Emitter<PenOptionsState> emit,
  ) {
    emit(state.copyWith(pickerColor: event.color, pickerHSV: event.color.hsv));
  }

  void _onUpdatePickerColor(
    _UpdatePickerColor event,
    Emitter<PenOptionsState> emit,
  ) {
    emit(state.copyWith(pickerColor: event.color, pickerHSV: event.color.hsv));
  }

  void _onUpdatePickerHSV(
    _UpdatePickerHSV event,
    Emitter<PenOptionsState> emit,
  ) {
    emit(
      state.copyWith(pickerHSV: event.hsv, pickerColor: event.hsv.toColor()),
    );
  }

  void _onToggleEditPalette(
    _ToggleEditPalette event,
    Emitter<PenOptionsState> emit,
  ) {
    if (event.paletteId == null || state.editingPaletteId == event.paletteId) {
      emit(state.copyWith(editingPaletteId: null, editingPaletteName: null));
    } else {
      final name = state.palettes
          .firstWhere((p) => p.id == event.paletteId)
          .name;
      emit(
        state.copyWith(
          editingPaletteId: event.paletteId,
          editingPaletteName: name,
        ),
      );
    }
  }

  void _onUpdateEditingPaletteName(
    _UpdateEditingPaletteName event,
    Emitter<PenOptionsState> emit,
  ) {
    emit(state.copyWith(editingPaletteName: event.name));
  }

  void _onSelectFigure(_SelectFigure event, Emitter<PenOptionsState> emit) {
    emit(state.copyWith(selectedFigure: event.figure));
  }

  void _onSelectColor(_SelectColor event, Emitter<PenOptionsState> emit) {
    emit(
      state.copyWith(
        selectedColor: event.color,
        selectedColorIndex: event.colorIndex,
      ),
    );
  }

  void _onUpdateThickness(
    _UpdateThickness event,
    Emitter<PenOptionsState> emit,
  ) {
    final clamped = event.thickness.clamp(
      DashboardConstants.minThickness,
      DashboardConstants.maxThickness,
    );
    emit(state.copyWith(thickness: clamped));
  }

  void _onSelectPalette(_SelectPalette event, Emitter<PenOptionsState> emit) {
    emit(_stateWithActivatedPalette(state, paletteId: event.paletteId));
  }

  void _onStartPaletteSelectionSession(
    _StartPaletteSelectionSession event,
    Emitter<PenOptionsState> emit,
  ) {
    emit(state.copyWith(pendingPaletteId: state.activePaletteId));
  }

  void _onSelectPendingPalette(
    _SelectPendingPalette event,
    Emitter<PenOptionsState> emit,
  ) {
    emit(state.copyWith(pendingPaletteId: event.paletteId));
  }

  void _onApplyPendingPaletteSelection(
    _ApplyPendingPaletteSelection event,
    Emitter<PenOptionsState> emit,
  ) {
    final pendingId = state.pendingPaletteId;
    if (pendingId == null) return;
    emit(_stateWithActivatedPalette(state, paletteId: pendingId));
  }

  void _onReorderPalettes(
    _ReorderPalettes event,
    Emitter<PenOptionsState> emit,
  ) {
    final palettes = List<ColorPalette>.from(state.palettes);
    var newIndex = event.newIndex;
    if (event.oldIndex < newIndex) newIndex -= 1;
    final item = palettes.removeAt(event.oldIndex);
    palettes.insert(newIndex, item);
    emit(state.copyWith(palettes: palettes));
  }

  void _onCreatePalette(_CreatePalette event, Emitter<PenOptionsState> emit) {
    final palettes = List<ColorPalette>.from(state.palettes);
    final name = DashboardPaletteUtils.getNextDuplicatedName(
      baseName: event.defaultName,
      existingNames: palettes.map((p) => p.name).toList(),
      copySuffix: event.copySuffix,
    );

    final newPalette = ColorPalette(
      id: uuid.v4(),
      name: name,
      colors: const [],
    );

    emit(state.copyWith(palettes: [...palettes, newPalette]));
  }

  void _onDuplicatePalette(
    _DuplicatePalette event,
    Emitter<PenOptionsState> emit,
  ) {
    final palettes = List<ColorPalette>.from(state.palettes);
    final sourcePalette = palettes.firstWhere((p) => p.id == event.paletteId);
    final duplicatedName = DashboardPaletteUtils.getNextDuplicatedName(
      baseName: sourcePalette.name,
      existingNames: palettes.map((p) => p.name).toList(),
      copySuffix: event.copySuffix,
    );

    final duplicatedPalette = sourcePalette.copyWith(
      id: uuid.v4(),
      name: duplicatedName,
      isEditable: true,
      colors: List<Color>.from(sourcePalette.colors),
    );

    emit(state.copyWith(palettes: [...palettes, duplicatedPalette]));
  }

  void _onRenamePalette(_RenamePalette event, Emitter<PenOptionsState> emit) {
    final updatedPalettes = state.palettes.map((p) {
      if (p.id == event.paletteId) {
        return p.copyWith(name: event.newName);
      }
      return p;
    }).toList();
    emit(state.copyWith(palettes: updatedPalettes));
  }

  void _onDeletePalette(_DeletePalette event, Emitter<PenOptionsState> emit) {
    final updatedPalettes = state.palettes
        .where((p) => p.id != event.paletteId)
        .toList();

    // If the active palette was deleted, select the first available one
    var activeId = state.activePaletteId;
    if (activeId == event.paletteId && updatedPalettes.isNotEmpty) {
      activeId = updatedPalettes.first.id;
    }

    emit(state.copyWith(palettes: updatedPalettes, activePaletteId: activeId));
  }

  void _onInitializePalettes(
    _InitializePalettes event,
    Emitter<PenOptionsState> emit,
  ) {
    if (event.palettes.isEmpty) return;
    final activePaletteId = DashboardPaletteUtils.resolveActivePaletteId(
      requestedPaletteId: event.activePaletteId ?? state.activePaletteId,
      palettes: event.palettes,
    );
    final activePalette = event.palettes.firstWhere(
      (palette) => palette.id == activePaletteId,
      orElse: () => event.palettes.first,
    );
    final visibleColors = activePalette.colors
        .where((color) => color.a > 0)
        .toList();
    final resolvedColorSelection = _resolveColorSelectionAfterPaletteInit(
      selectedColor: event.selectedColor ?? state.selectedColor,
      selectedColorIndex: event.selectedColorIndex ?? state.selectedColorIndex,
      visibleColors: visibleColors,
    );
    emit(
      state.copyWith(
        palettes: event.palettes,
        activePaletteId: activePaletteId,
        selectedColor: resolvedColorSelection.color,
        selectedColorIndex: resolvedColorSelection.colorIndex,
        thickness: (event.thickness ?? state.thickness).clamp(
          DashboardConstants.minThickness,
          DashboardConstants.maxThickness,
        ),
        selectedFigure: event.selectedFigure ?? state.selectedFigure,
      ),
    );
  }

  void _onUpdatePaletteColor(
    _UpdatePaletteColor event,
    Emitter<PenOptionsState> emit,
  ) {
    final updatedPalettes = state.palettes.map((p) {
      if (p.id == event.paletteId) {
        final updatedColors = List<Color>.from(p.colors);
        while (updatedColors.length <= event.colorIndex) {
          updatedColors.add(const Color(0x00000000));
        }
        updatedColors[event.colorIndex] = event.color;
        return p.copyWith(colors: updatedColors);
      }
      return p;
    }).toList();
    var selectedColor = state.selectedColor;
    var selectedColorIndex = state.selectedColorIndex;
    if (event.paletteId == state.activePaletteId &&
        state.selectedColorIndex == event.colorIndex) {
      selectedColor = event.color;
      selectedColorIndex = event.colorIndex;
    }
    emit(
      state.copyWith(
        palettes: updatedPalettes,
        selectedColor: selectedColor,
        selectedColorIndex: selectedColorIndex,
      ),
    );
  }

  PenOptionsState _stateWithActivatedPalette(
    PenOptionsState source, {
    required String paletteId,
  }) {
    final palette = source.palettes.firstWhere(
      (item) => item.id == paletteId,
      orElse: () => source.activePalette,
    );
    final visibleColors = palette.colors.where((color) => color.a > 0).toList();
    final resolvedColorSelection = _resolveColorSelectionAfterPaletteInit(
      selectedColor: source.selectedColor,
      selectedColorIndex: source.selectedColorIndex,
      visibleColors: visibleColors,
    );
    if (visibleColors.isEmpty ||
        (resolvedColorSelection.color == source.selectedColor &&
            resolvedColorSelection.colorIndex == source.selectedColorIndex &&
            source.activePaletteId == paletteId)) {
      return source.copyWith(activePaletteId: paletteId);
    }
    return source.copyWith(
      activePaletteId: paletteId,
      selectedColor: resolvedColorSelection.color,
      selectedColorIndex: resolvedColorSelection.colorIndex,
    );
  }

  ({Color color, int? colorIndex}) _resolveColorSelectionAfterPaletteInit({
    required Color selectedColor,
    required int? selectedColorIndex,
    required List<Color> visibleColors,
  }) {
    if (visibleColors.isEmpty) {
      return (color: selectedColor, colorIndex: selectedColorIndex);
    }

    if (selectedColorIndex == null) {
      final matchedIndex = visibleColors.indexOf(selectedColor);
      if (matchedIndex != -1) {
        return (color: selectedColor, colorIndex: matchedIndex);
      }
      // Custom colors are represented by null index; keep them across palette
      // re-initialization and only reset on app restart.
      return (color: selectedColor, colorIndex: null);
    }

    final indexedColorIsStillValid =
        selectedColorIndex >= 0 &&
        selectedColorIndex < visibleColors.length &&
        visibleColors[selectedColorIndex] == selectedColor;
    if (indexedColorIsStillValid) {
      return (color: selectedColor, colorIndex: selectedColorIndex);
    }

    final matchedIndex = visibleColors.indexOf(selectedColor);
    if (matchedIndex != -1) {
      return (color: selectedColor, colorIndex: matchedIndex);
    }

    return (color: visibleColors.first, colorIndex: 0);
  }
}
