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
class CanvasEditOptionsBloc
    extends SafeBloc<CanvasEditOptionsEvent, CanvasEditOptionsState> {
  CanvasEditOptionsBloc() : super(const CanvasEditOptionsState()) {
    on<_UpdateStrokeStyleRequested>(_onUpdateStrokeStyleRequested);
    on<_DuplicateStrokeRequested>(_onDuplicateStrokeRequested);
    on<_DeleteStrokeRequested>(_onDeleteStrokeRequested);
    on<_UpdateShapeStyleRequested>(_onUpdateShapeStyleRequested);
    on<_DuplicateShapeRequested>(_onDuplicateShapeRequested);
    on<_DeleteShapeRequested>(_onDeleteShapeRequested);
    on<_DuplicateStickerRequested>(_onDuplicateStickerRequested);
    on<_DeleteStickerRequested>(_onDeleteStickerRequested);
    on<_UpdateTextStyleRequested>(_onUpdateTextStyleRequested);
    on<_DuplicateTextRequested>(_onDuplicateTextRequested);
    on<_DeleteTextRequested>(_onDeleteTextRequested);
    on<_DuplicateSelectedItemsRequested>(_onDuplicateSelectedItemsRequested);
    on<_DeleteSelectedItemsRequested>(_onDeleteSelectedItemsRequested);
  }

  final _uuid = const Uuid();

  void _onUpdateStrokeStyleRequested(
    _UpdateStrokeStyleRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final strokes = event.strokes;
    final strokeIndex = strokes.indexWhere((s) => s.id == itemId);
    if (strokeIndex == -1) return;

    final updated = List<DrawingStroke>.from(strokes);
    final stroke = updated[strokeIndex];
    final nextThickness = event.thickness ?? stroke.thickness;

    var updatedStroke = stroke.copyWith(
      color: event.color ?? stroke.color,
      thickness: nextThickness,
    );
    Map<String, Offset>? updatedPositions;

    if (event.thickness != null && nextThickness != stroke.thickness) {
      // Re-normalize from absolute canvas coordinates after thickness change.
      // This guarantees stable top-left anchoring and exact bounds size.
      final currentPosition = event.itemPositions[itemId] ?? Offset.zero;
      final canvasTopLeft = DashboardPositionUtils.centerRelativeToCanvas(
        currentPosition,
      );
      final absolutePoints = updatedStroke.points
          .map((point) => point.translate(canvasTopLeft.dx, canvasTopLeft.dy))
          .toList();
      final absoluteStroke = updatedStroke.copyWith(points: absolutePoints);
      final (normalizedStroke, normalizedPosition) =
          DashboardCanvasEditUtils.normalizeStroke(absoluteStroke);
      updatedStroke = normalizedStroke;
      updatedPositions = Map<String, Offset>.from(event.itemPositions)
        ..[itemId] = normalizedPosition;
    }

    updated[strokeIndex] = updatedStroke;

    emit(
      state.copyWith(
        patch: StrokeEditPatch(strokes: updated, positions: updatedPositions),
        shapePatch: null,
        stickerPatch: null,
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onDuplicateStrokeRequested(
    _DuplicateStrokeRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final strokes = event.strokes;
    final itemPositions = event.itemPositions;
    final itemRotations = event.itemRotations;
    final strokeIndex = strokes.indexWhere((s) => s.id == itemId);
    if (strokeIndex == -1) return;

    final source = strokes[strokeIndex];
    final newId = _uuid.v4();
    final duplicatedStroke = source.copyWith(id: newId);
    final updatedStrokes = [...strokes, duplicatedStroke];

    final currentPos = itemPositions[itemId] ?? Offset.zero;
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..[newId] = currentPos.translate(10, 10);
    final updatedRotations = Map<String, int>.from(itemRotations)
      ..[newId] = itemRotations[itemId] ?? 0;

    emit(
      state.copyWith(
        patch: StrokeEditPatch(
          strokes: updatedStrokes,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: {newId},
        ),
        shapePatch: null,
        stickerPatch: null,
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onDeleteStrokeRequested(
    _DeleteStrokeRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final strokes = event.strokes;
    final itemPositions = event.itemPositions;
    final selectedItemIds = event.selectedItemIds;
    if (!strokes.any((s) => s.id == itemId)) return;

    final updatedStrokes = strokes.where((s) => s.id != itemId).toList();
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..remove(itemId);
    final updatedSelection = Set<String>.from(selectedItemIds)..remove(itemId);

    emit(
      state.copyWith(
        patch: StrokeEditPatch(
          strokes: updatedStrokes,
          positions: updatedPositions,
          selectedItemIds: updatedSelection,
        ),
        shapePatch: null,
        stickerPatch: null,
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onUpdateShapeStyleRequested(
    _UpdateShapeStyleRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final shapes = event.shapes;
    final shapeIndex = shapes.indexWhere((s) => s.id == itemId);
    if (shapeIndex == -1) return;

    final updated = List<DrawingShape>.from(shapes);
    final shape = updated[shapeIndex];
    updated[shapeIndex] = shape.copyWith(
      fillColor: event.fillColor ?? shape.fillColor,
      borderColor: event.borderColor ?? shape.borderColor,
    );

    emit(
      state.copyWith(
        patch: null,
        shapePatch: ShapeEditPatch(shapes: updated),
        stickerPatch: null,
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onDuplicateShapeRequested(
    _DuplicateShapeRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final shapes = event.shapes;
    final itemPositions = event.itemPositions;
    final itemRotations = event.itemRotations;
    final shapeIndex = shapes.indexWhere((s) => s.id == itemId);
    if (shapeIndex == -1) return;

    final source = shapes[shapeIndex];
    final newId = _uuid.v4();
    final duplicatedShape = source.copyWith(id: newId);
    final updatedShapes = [...shapes, duplicatedShape];

    final currentPos = itemPositions[itemId] ?? Offset.zero;
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..[newId] = currentPos.translate(10, 10);
    final updatedRotations = Map<String, int>.from(itemRotations)
      ..[newId] = itemRotations[itemId] ?? 0;

    emit(
      state.copyWith(
        patch: null,
        shapePatch: ShapeEditPatch(
          shapes: updatedShapes,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: {newId},
        ),
        stickerPatch: null,
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onDeleteShapeRequested(
    _DeleteShapeRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final shapes = event.shapes;
    final itemPositions = event.itemPositions;
    final selectedItemIds = event.selectedItemIds;
    if (!shapes.any((s) => s.id == itemId)) return;

    final updatedShapes = shapes.where((s) => s.id != itemId).toList();
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..remove(itemId);
    final updatedSelection = Set<String>.from(selectedItemIds)..remove(itemId);

    emit(
      state.copyWith(
        patch: null,
        shapePatch: ShapeEditPatch(
          shapes: updatedShapes,
          positions: updatedPositions,
          selectedItemIds: updatedSelection,
        ),
        stickerPatch: null,
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onDuplicateStickerRequested(
    _DuplicateStickerRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final stickers = event.stickers;
    final itemPositions = event.itemPositions;
    final itemRotations = event.itemRotations;
    final stickerIndex = stickers.indexWhere((s) => s.id == itemId);
    if (stickerIndex == -1) return;

    final source = stickers[stickerIndex];
    final newId = _uuid.v4();
    final duplicatedSticker = source.copyWith(id: newId);
    final updatedStickers = [...stickers, duplicatedSticker];

    final currentPos = itemPositions[itemId] ?? Offset.zero;
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..[newId] = currentPos.translate(10, 10);
    final updatedRotations = Map<String, int>.from(itemRotations)
      ..[newId] = itemRotations[itemId] ?? 0;

    emit(
      state.copyWith(
        patch: null,
        shapePatch: null,
        stickerPatch: StickerEditPatch(
          stickers: updatedStickers,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: {newId},
        ),
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onDeleteStickerRequested(
    _DeleteStickerRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final stickers = event.stickers;
    final itemPositions = event.itemPositions;
    final selectedItemIds = event.selectedItemIds;
    if (!stickers.any((s) => s.id == itemId)) return;

    final updatedStickers = stickers.where((s) => s.id != itemId).toList();
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..remove(itemId);
    final updatedSelection = Set<String>.from(selectedItemIds)..remove(itemId);

    emit(
      state.copyWith(
        patch: null,
        shapePatch: null,
        stickerPatch: StickerEditPatch(
          stickers: updatedStickers,
          positions: updatedPositions,
          selectedItemIds: updatedSelection,
        ),
        textPatch: null,
        revision: state.revision + 1,
      ),
    );
  }

  void _onUpdateTextStyleRequested(
    _UpdateTextStyleRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final textItems = event.textItems;
    final textIndex = textItems.indexWhere((t) => t.id == itemId);
    if (textIndex == -1) return;

    final updated = List<CanvasItem>.from(textItems);
    final textItem = updated[textIndex];
    updated[textIndex] = textItem.copyWith(
      textColor: event.textColor ?? textItem.textColor,
      fontOption: event.fontOption ?? textItem.fontOption,
      fontSize: event.fontSizeOption?.size ?? textItem.fontSize,
      isBold: event.isBold ?? textItem.isBold,
      isItalic: event.isItalic ?? textItem.isItalic,
      isUnderline: event.isUnderline ?? textItem.isUnderline,
      isStrikeThrough: event.isStrikeThrough ?? textItem.isStrikeThrough,
      textAlign: event.textAlign ?? textItem.textAlign,
    );

    emit(
      state.copyWith(
        patch: null,
        shapePatch: null,
        stickerPatch: null,
        textPatch: TextEditPatch(textItems: updated),
        revision: state.revision + 1,
      ),
    );
  }

  void _onDuplicateTextRequested(
    _DuplicateTextRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final textItems = event.textItems;
    final itemPositions = event.itemPositions;
    final itemRotations = event.itemRotations;
    final textIndex = textItems.indexWhere((t) => t.id == itemId);
    if (textIndex == -1) return;

    final source = textItems[textIndex];
    final newId = _uuid.v4();
    final duplicatedText = source.copyWith(id: newId);
    final updatedTextItems = [...textItems, duplicatedText];

    final currentPos = itemPositions[itemId] ?? Offset.zero;
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..[newId] = currentPos.translate(10, 10);
    final updatedRotations = Map<String, int>.from(itemRotations)
      ..[newId] = itemRotations[itemId] ?? 0;

    emit(
      state.copyWith(
        patch: null,
        shapePatch: null,
        stickerPatch: null,
        textPatch: TextEditPatch(
          textItems: updatedTextItems,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: {newId},
        ),
        revision: state.revision + 1,
      ),
    );
  }

  void _onDeleteTextRequested(
    _DeleteTextRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final itemId = event.itemId;
    final textItems = event.textItems;
    final itemPositions = event.itemPositions;
    final selectedItemIds = event.selectedItemIds;
    if (!textItems.any((t) => t.id == itemId)) return;

    final updatedTextItems = textItems.where((t) => t.id != itemId).toList();
    final updatedPositions = Map<String, Offset>.from(itemPositions)
      ..remove(itemId);
    final updatedSelection = Set<String>.from(selectedItemIds)..remove(itemId);

    emit(
      state.copyWith(
        patch: null,
        shapePatch: null,
        stickerPatch: null,
        textPatch: TextEditPatch(
          textItems: updatedTextItems,
          positions: updatedPositions,
          selectedItemIds: updatedSelection,
        ),
        revision: state.revision + 1,
      ),
    );
  }

  void _onDuplicateSelectedItemsRequested(
    _DuplicateSelectedItemsRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final selectedIds = event.selectedItemIds;
    if (selectedIds.isEmpty) return;

    final updatedPositions = Map<String, Offset>.from(event.itemPositions);
    final updatedRotations = Map<String, int>.from(event.itemRotations);
    final updatedTextItems = List<CanvasItem>.from(event.textItems);
    final updatedStrokes = List<DrawingStroke>.from(event.strokes);
    final updatedShapes = List<DrawingShape>.from(event.shapes);
    final updatedStickers = List<DrawingSticker>.from(event.stickers);
    final duplicatedIds = <String>{};

    for (final item in event.textItems.where(
      (item) => selectedIds.contains(item.id),
    )) {
      final newId = _uuid.v4();
      updatedTextItems.add(item.copyWith(id: newId));
      final currentPos = event.itemPositions[item.id] ?? item.position;
      updatedPositions[newId] = currentPos.translate(10, 10);
      updatedRotations[newId] = event.itemRotations[item.id] ?? 0;
      duplicatedIds.add(newId);
    }

    for (final stroke in event.strokes.where(
      (item) => selectedIds.contains(item.id),
    )) {
      final newId = _uuid.v4();
      updatedStrokes.add(stroke.copyWith(id: newId));
      final currentPos = event.itemPositions[stroke.id] ?? Offset.zero;
      updatedPositions[newId] = currentPos.translate(10, 10);
      updatedRotations[newId] = event.itemRotations[stroke.id] ?? 0;
      duplicatedIds.add(newId);
    }

    for (final shape in event.shapes.where(
      (item) => selectedIds.contains(item.id),
    )) {
      final newId = _uuid.v4();
      updatedShapes.add(shape.copyWith(id: newId));
      final currentPos = event.itemPositions[shape.id] ?? Offset.zero;
      updatedPositions[newId] = currentPos.translate(10, 10);
      updatedRotations[newId] = event.itemRotations[shape.id] ?? 0;
      duplicatedIds.add(newId);
    }

    for (final sticker in event.stickers.where(
      (item) => selectedIds.contains(item.id),
    )) {
      final newId = _uuid.v4();
      updatedStickers.add(sticker.copyWith(id: newId));
      final currentPos = event.itemPositions[sticker.id] ?? Offset.zero;
      updatedPositions[newId] = currentPos.translate(10, 10);
      updatedRotations[newId] = event.itemRotations[sticker.id] ?? 0;
      duplicatedIds.add(newId);
    }

    if (duplicatedIds.isEmpty) return;

    emit(
      state.copyWith(
        patch: StrokeEditPatch(
          strokes: updatedStrokes,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: duplicatedIds,
        ),
        shapePatch: ShapeEditPatch(
          shapes: updatedShapes,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: duplicatedIds,
        ),
        stickerPatch: StickerEditPatch(
          stickers: updatedStickers,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: duplicatedIds,
        ),
        textPatch: TextEditPatch(
          textItems: updatedTextItems,
          positions: updatedPositions,
          rotations: updatedRotations,
          selectedItemIds: duplicatedIds,
        ),
        revision: state.revision + 1,
      ),
    );
  }

  void _onDeleteSelectedItemsRequested(
    _DeleteSelectedItemsRequested event,
    Emitter<CanvasEditOptionsState> emit,
  ) {
    final selectedIds = event.selectedItemIds;
    if (selectedIds.isEmpty) return;

    final updatedTextItems = event.textItems
        .where((item) => !selectedIds.contains(item.id))
        .toList();
    final updatedStrokes = event.strokes
        .where((item) => !selectedIds.contains(item.id))
        .toList();
    final updatedShapes = event.shapes
        .where((item) => !selectedIds.contains(item.id))
        .toList();
    final updatedStickers = event.stickers
        .where((item) => !selectedIds.contains(item.id))
        .toList();
    final updatedPositions = Map<String, Offset>.from(event.itemPositions)
      ..removeWhere((key, _) => selectedIds.contains(key));

    emit(
      state.copyWith(
        patch: StrokeEditPatch(
          strokes: updatedStrokes,
          positions: updatedPositions,
          selectedItemIds: const {},
        ),
        shapePatch: ShapeEditPatch(
          shapes: updatedShapes,
          positions: updatedPositions,
          selectedItemIds: const {},
        ),
        stickerPatch: StickerEditPatch(
          stickers: updatedStickers,
          positions: updatedPositions,
          selectedItemIds: const {},
        ),
        textPatch: TextEditPatch(
          textItems: updatedTextItems,
          positions: updatedPositions,
          selectedItemIds: const {},
        ),
        revision: state.revision + 1,
      ),
    );
  }
}
