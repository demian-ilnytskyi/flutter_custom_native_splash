import 'dart:async';

import 'package:flutter/foundation.dart';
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
class CanvasBloc extends SafeBloc<CanvasEvent, CanvasState> {
  CanvasBloc() : super(CanvasState.initial()) {
    on<_InitializeItems>(_onInitializeItems);
    on<_UpdateItemPosition>(_onUpdateItemPosition);
    on<_SetZoom>(_onSetZoom);
    on<_UpdateVisibleCanvasRect>(_onUpdateVisibleCanvasRect);
    on<_UpdateTouchPointers>(_onUpdateTouchPointers);
    on<_SetTrackpadPanZoomActive>(_onSetTrackpadPanZoomActive);
    on<_StartLassoSelection>(_onStartLassoSelection);
    on<_UpdateLassoSelection>(_onUpdateLassoSelection);
    on<_EndLassoSelection>(_onEndLassoSelection);
    on<_SelectItem>(_onSelectItem);
    on<_ClearSelection>(_onClearSelection);
    on<_DragStarted>(_onDragStarted);
    on<_DragEnded>(_onDragEnded);
    on<_AddTextItem>(_onAddTextItem);
    on<_UpdateTextItemLabel>(_onUpdateTextItemLabel);
    on<_SetTextItems>(_onSetTextItems);
    on<_SetDrawingStrokes>(_onSetDrawingStrokes);
    on<_SetDrawingShapes>(_onSetDrawingShapes);
    on<_SetCanvasStickers>(_onSetCanvasStickers);
    on<_SetItemPositions>(_onSetItemPositions);
    on<_SetItemRotations>(_onSetItemRotations);
    on<_SetSelectedItemIds>(_onSetSelectedItemIds);
    on<_StartEditingTextItem>(_onStartEditingTextItem);
    on<_FinishEditingTextItem>(_onFinishEditingTextItem);
    on<_UpdateItemSize>(_onUpdateItemSize);
    on<_UpdateGroupItemsSize>(_onUpdateGroupItemsSize);
    on<_StartDrawing>(_onStartDrawing);
    on<_UpdateDrawing>(_onUpdateDrawing);
    on<_EndDrawing>(_onEndDrawing);
    on<_StartDrawingShape>(_onStartDrawingShape);
    on<_UpdateDrawingShape>(_onUpdateDrawingShape);
    on<_EndDrawingShape>(_onEndDrawingShape);
    on<_StartCanvasSticker>(_onStartCanvasSticker);
    on<_UpdateCanvasSticker>(_onUpdateCanvasSticker);
    on<_EndCanvasSticker>(_onEndCanvasSticker);
    on<_RotateItemCounterClockwise>(_onRotateItemCounterClockwise);
    on<_UnlockItemRotation>(_onUnlockItemRotation);
    on<_RotationDragStarted>(_onRotationDragStarted);
    on<_RotationDragEnded>(_onRotationDragEnded);
    on<_Undo>(_onUndo);
    on<_Redo>(_onRedo);
    on<_ResetView>(_onResetView);
  }

  final uuid = const Uuid();
  CanvasItemsSnapshot? _interactionStartSnapshot;

  void _onAddTextItem(_AddTextItem event, Emitter<CanvasState> emit) {
    final textItem = CanvasItem(
      id: uuid.v4(),
      sheetId: event.sheetId,
      x: event.position.dx,
      y: event.position.dy,
      label: event.label,
    );

    _emitWithHistory(
      emit,
      state.copyWith(
        textItems: [...state.textItems, textItem],
        itemPositions: {...state.itemPositions, textItem.id: event.position},
        selectedItemIds: const {},
        editingTextItemId: textItem.id,
        selectAllTextItemId: textItem.id,
      ),
    );
  }

  void _onUpdateTextItemLabel(
    _UpdateTextItemLabel event,
    Emitter<CanvasState> emit,
  ) {
    final textIndex = state.textItems.indexWhere((t) => t.id == event.itemId);
    if (textIndex == -1) return;

    final updated = List<CanvasItem>.from(state.textItems);
    updated[textIndex] = updated[textIndex].copyWith(label: event.label);
    _emitWithHistory(emit, state.copyWith(textItems: updated));
  }

  void _onSetDrawingStrokes(
    _SetDrawingStrokes event,
    Emitter<CanvasState> emit,
  ) => _emitWithHistory(emit, state.copyWith(drawingStrokes: event.strokes));

  void _onSetTextItems(_SetTextItems event, Emitter<CanvasState> emit) =>
      _emitWithHistory(emit, state.copyWith(textItems: event.textItems));

  void _onSetDrawingShapes(
    _SetDrawingShapes event,
    Emitter<CanvasState> emit,
  ) => _emitWithHistory(emit, state.copyWith(drawingShapes: event.shapes));

  void _onSetCanvasStickers(
    _SetCanvasStickers event,
    Emitter<CanvasState> emit,
  ) => _emitWithHistory(emit, state.copyWith(drawingStickers: event.stickers));

  void _onSetItemPositions(
    _SetItemPositions event,
    Emitter<CanvasState> emit,
  ) => _emitWithHistory(
    emit,
    state.copyWith(itemPositions: event.itemPositions),
  );

  void _onSetItemRotations(_SetItemRotations event, Emitter<CanvasState> emit) {
    final normalizedRotations = <String, int>{};
    for (final entry in event.itemRotations.entries) {
      normalizedRotations[entry.key] =
          DashboardCanvasRotationUtils.normalizeDegrees(entry.value);
    }
    _emitWithHistory(emit, state.copyWith(itemRotations: normalizedRotations));
  }

  void _onSetSelectedItemIds(
    _SetSelectedItemIds event,
    Emitter<CanvasState> emit,
  ) => emit(state.copyWith(selectedItemIds: event.selectedItemIds));

  void _onStartEditingTextItem(
    _StartEditingTextItem event,
    Emitter<CanvasState> emit,
  ) {
    emit(
      state.copyWith(
        editingTextItemId: event.itemId,
        selectedItemIds: {event.itemId},
        selectAllTextItemId: null,
      ),
    );
  }

  void _onFinishEditingTextItem(
    _FinishEditingTextItem event,
    Emitter<CanvasState> emit,
  ) {
    if (state.editingTextItemId == null) return;
    emit(state.copyWith(editingTextItemId: null, selectAllTextItemId: null));
  }

  void _onStartDrawingShape(
    _StartDrawingShape event,
    Emitter<CanvasState> emit,
  ) {
    final shape = DrawingShape(
      id: uuid.v4(),
      shape: event.shape,
      fillColor: event.fillColor,
      borderColor: event.borderColor,
      borderWidth: event.borderWidth,
      width: 0,
      height: 0,
      startPoint: event.position,
      endPoint: event.position,
    );
    emit(
      state.copyWith(
        activeShape: shape,
        initialStartPoint: event.position,
        activeSticker: null,
      ),
    );
  }

  void _onUpdateDrawingShape(
    _UpdateDrawingShape event,
    Emitter<CanvasState> emit,
  ) {
    final activeShape = state.activeShape;
    final initialStartPoint = state.initialStartPoint;
    if (activeShape == null || initialStartPoint == null) return;

    final currentEnd = event.position;
    if (activeShape.shape == Shapes.arrow || activeShape.shape == Shapes.line) {
      emit(
        state.copyWith(
          activeShape: activeShape.copyWith(
            startPoint: initialStartPoint,
            endPoint: currentEnd,
          ),
        ),
      );
      return;
    }
    final rect = Rect.fromPoints(initialStartPoint, currentEnd);

    emit(
      state.copyWith(
        activeShape: activeShape.copyWith(
          width: rect.width,
          height: rect.height,
          startPoint: rect.topLeft,
          endPoint: currentEnd,
        ),
      ),
    );
  }

  void _onEndDrawingShape(_EndDrawingShape event, Emitter<CanvasState> emit) {
    var activeShape = state.activeShape;
    if (activeShape == null) return;

    if (activeShape.shape == Shapes.arrow || activeShape.shape == Shapes.line) {
      final start = activeShape.startPoint;
      final end = DashboardCanvasEditUtils.resolveArrowEndForFinalize(
        start: start,
        currentEnd: activeShape.endPoint,
      );
      activeShape = activeShape.copyWith(endPoint: end);
    } else if (activeShape.width < 5 && activeShape.height < 5) {
      final rect = Rect.fromCenter(
        center: activeShape.startPoint,
        width: DashboardConstants.defaultShapeSize,
        height: DashboardConstants.defaultShapeSize,
      );

      activeShape = activeShape.copyWith(
        width: rect.width,
        height: rect.height,
        startPoint: rect.topLeft,
      );
    } else if (state.initialStartPoint != null &&
        DashboardCanvasEditUtils.shouldConstrainShapeAspectRatio(
          activeShape.shape,
        )) {
      final constrainedRect =
          DashboardCanvasEditUtils.constrainedShapeRectForDrawing(
            start: state.initialStartPoint!,
            end: activeShape.endPoint,
            shape: activeShape.shape,
          );
      activeShape = activeShape.copyWith(
        width: constrainedRect.width,
        height: constrainedRect.height,
        startPoint: constrainedRect.topLeft,
      );
    }

    final (normalizedShape, centerRelativePosition) =
        DashboardCanvasEditUtils.normalizeShape(activeShape);

    _emitWithHistory(
      emit,
      state.copyWith(
        drawingShapes: [...state.drawingShapes, normalizedShape],
        itemPositions: {
          ...state.itemPositions,
          normalizedShape.id: centerRelativePosition,
        },
        selectedItemIds: const {},
        activeShape: null,
        activeSticker: null,
        initialStartPoint: null,
      ),
    );
  }

  void _onStartCanvasSticker(
    _StartCanvasSticker event,
    Emitter<CanvasState> emit,
  ) {
    final sticker = DrawingSticker(
      id: uuid.v4(),
      url: event.url,
      storagePath: event.storagePath,
      width: 0,
      height: 0,
      startPoint: event.position,
      endPoint: event.position,
    );
    emit(
      state.copyWith(
        activeSticker: sticker,
        initialStartPoint: event.position,
        activeShape: null,
        activeStroke: null,
      ),
    );
  }

  void _onUpdateCanvasSticker(
    _UpdateCanvasSticker event,
    Emitter<CanvasState> emit,
  ) {
    final activeSticker = state.activeSticker;
    final initialStartPoint = state.initialStartPoint;
    if (activeSticker == null || initialStartPoint == null) return;

    final rect = DashboardCanvasEditUtils.rawStickerRectForDrawing(
      start: initialStartPoint,
      end: event.position,
    );
    emit(
      state.copyWith(
        activeSticker: activeSticker.copyWith(
          width: rect.width,
          height: rect.height,
          startPoint: rect.topLeft,
          endPoint: event.position,
        ),
      ),
    );
  }

  void _onEndCanvasSticker(_EndCanvasSticker event, Emitter<CanvasState> emit) {
    var sticker = state.activeSticker;
    if (sticker == null) return;

    if (sticker.width < 5 && sticker.height < 5) {
      final rect = Rect.fromCenter(
        center: sticker.startPoint,
        width: DashboardConstants.defaultShapeSize,
        height: DashboardConstants.defaultShapeSize,
      );
      sticker = sticker.copyWith(
        width: rect.width,
        height: rect.height,
        startPoint: rect.topLeft,
      );
    } else if (state.initialStartPoint != null) {
      final constrainedRect =
          DashboardCanvasEditUtils.constrainedStickerRectForFinalize(
            start: state.initialStartPoint!,
            end: sticker.endPoint,
          );
      sticker = sticker.copyWith(
        width: constrainedRect.width,
        height: constrainedRect.height,
        startPoint: constrainedRect.topLeft,
      );
    }

    final (normalizedSticker, centerRelativePosition) =
        DashboardCanvasEditUtils.normalizeDrawingSticker(sticker);

    _emitWithHistory(
      emit,
      state.copyWith(
        drawingStickers: [...state.drawingStickers, normalizedSticker],
        itemPositions: {
          ...state.itemPositions,
          normalizedSticker.id: centerRelativePosition,
        },
        selectedItemIds: const {},
        activeSticker: null,
        initialStartPoint: null,
      ),
    );
  }

  void _onStartDrawing(_StartDrawing event, Emitter<CanvasState> emit) {
    final stroke = DrawingStroke(
      id: uuid.v4(),
      points: [Offset(event.position.dx, event.position.dy)],
      color: event.color,
      thickness: event.thickness,
      figure: event.figure,
    );
    emit(state.copyWith(activeStroke: stroke));
  }

  void _onUpdateDrawing(_UpdateDrawing event, Emitter<CanvasState> emit) {
    final activeStroke = state.activeStroke;
    if (activeStroke == null) return;

    final updatedPoints = [
      ...activeStroke.points,
      Offset(event.position.dx, event.position.dy),
    ];
    emit(
      state.copyWith(
        activeStroke: activeStroke.copyWith(points: updatedPoints),
      ),
    );
  }

  void _onEndDrawing(_EndDrawing event, Emitter<CanvasState> emit) {
    final activeStroke = state.activeStroke;
    if (activeStroke == null) return;

    if (activeStroke.points.length < 2) {
      emit(state.copyWith(activeStroke: null));
      return;
    }

    final (normalizedStroke, position) =
        DashboardCanvasEditUtils.normalizeStroke(activeStroke);

    _emitWithHistory(
      emit,
      state.copyWith(
        drawingStrokes: [...state.drawingStrokes, normalizedStroke],
        itemPositions: {...state.itemPositions, normalizedStroke.id: position},
        selectedItemIds: const {},
        activeStroke: null,
      ),
    );
  }

  void _onInitializeItems(_InitializeItems event, Emitter<CanvasState> emit) {
    final positions = <String, Offset>{};
    final rotations = <String, int>{};
    final rawTextItems = <CanvasItem>[];
    final strokes = <DrawingStroke>[];
    final shapes = <DrawingShape>[];
    final stickers = <DrawingSticker>[];
    final sortedItems = DashboardCanvasDataUtils.sortCanvasItemsByStackOrder(
      event.items,
    );
    for (final item in sortedItems) {
      positions[item.id] = Offset(item.x, item.y);
      rotations[item.id] =
          DashboardCanvasRotationUtils.normalizeStoredRotationDegrees(
            item.rotationQuarterTurns,
          );
      if (item.isText) {
        rawTextItems.add(item);
      } else if (item.isStroke && item.strokeData != null) {
        strokes.add(item.strokeData!);
      } else if (item.isShape && item.shapeData != null) {
        shapes.add(item.shapeData!);
      } else if (item.isSticker && item.stickerData != null) {
        stickers.add(item.stickerData!);
      }
    }
    final textItems = _normalizeTextItemsWithPositions(
      rawTextItems,
      positions,
      rotations,
    );
    final normalizedCurrentTextItems = _normalizeTextItemsWithPositions(
      state.textItems,
      state.itemPositions,
      state.itemRotations,
    );

    final isSameState =
        mapEquals(state.itemPositions, positions) &&
        mapEquals(state.itemRotations, rotations) &&
        listEquals(normalizedCurrentTextItems, textItems) &&
        listEquals(state.drawingStrokes, strokes) &&
        listEquals(state.drawingShapes, shapes) &&
        listEquals(state.drawingStickers, stickers);
    if (isSameState) {
      return;
    }

    if (event.resetHistory) {
      _interactionStartSnapshot = null;
      emit(
        state.copyWith(
          itemPositions: positions,
          itemRotations: rotations,
          textItems: textItems,
          drawingStrokes: strokes,
          drawingShapes: shapes,
          drawingStickers: stickers,
          undoHistory: const [],
          redoHistory: const [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        itemPositions: positions,
        itemRotations: rotations,
        textItems: textItems,
        drawingStrokes: strokes,
        drawingShapes: shapes,
        drawingStickers: stickers,
      ),
    );
  }

  Future<void> _onUpdateItemPosition(
    _UpdateItemPosition event,
    Emitter<CanvasState> emit,
  ) async {
    final updatedPositions = _calculateUpdatedPositions(event);
    emit(state.copyWith(itemPositions: updatedPositions));
  }

  void _onSetZoom(_SetZoom event, Emitter<CanvasState> emit) {
    // Ignore no-op scale updates to reduce high-frequency rebuilds while panning.
    if ((state.scale - event.scale).abs() < DashboardConstants.zoomEpsilon) {
      return;
    }
    emit(state.copyWith(scale: event.scale));
  }

  void _onUpdateVisibleCanvasRect(
    _UpdateVisibleCanvasRect event,
    Emitter<CanvasState> emit,
  ) {
    final previousRect = state.visibleCanvasRect;
    if (previousRect != null &&
        (previousRect.left - event.visibleCanvasRect.left).abs() <
            DashboardConstants.zoomEpsilon &&
        (previousRect.top - event.visibleCanvasRect.top).abs() <
            DashboardConstants.zoomEpsilon &&
        (previousRect.right - event.visibleCanvasRect.right).abs() <
            DashboardConstants.zoomEpsilon &&
        (previousRect.bottom - event.visibleCanvasRect.bottom).abs() <
            DashboardConstants.zoomEpsilon) {
      return;
    }
    emit(state.copyWith(visibleCanvasRect: event.visibleCanvasRect));
  }

  void _onUpdateTouchPointers(
    _UpdateTouchPointers event,
    Emitter<CanvasState> emit,
  ) {
    final next = (state.activeTouchPointers + event.delta).clamp(
      0,
      DashboardConstants.maxTrackedTouchPointers,
    );
    if (next == state.activeTouchPointers) return;
    final shouldClearLasso =
        next >= DashboardConstants.minTouchPointersForCanvasNavigation;
    emit(
      state.copyWith(
        activeTouchPointers: next,
        lassoStartPosition: shouldClearLasso ? null : state.lassoStartPosition,
        lassoCurrentPosition: shouldClearLasso
            ? null
            : state.lassoCurrentPosition,
      ),
    );
  }

  void _onSetTrackpadPanZoomActive(
    _SetTrackpadPanZoomActive event,
    Emitter<CanvasState> emit,
  ) {
    if (state.isTrackpadPanZoomActive == event.isActive) return;
    emit(
      state.copyWith(
        isTrackpadPanZoomActive: event.isActive,
        lassoStartPosition: event.isActive ? null : state.lassoStartPosition,
        lassoCurrentPosition: event.isActive
            ? null
            : state.lassoCurrentPosition,
      ),
    );
  }

  void _onStartLassoSelection(
    _StartLassoSelection event,
    Emitter<CanvasState> emit,
  ) {
    emit(
      state.copyWith(
        lassoStartPosition: event.position,
        lassoCurrentPosition: event.position,
      ),
    );
  }

  void _onUpdateLassoSelection(
    _UpdateLassoSelection event,
    Emitter<CanvasState> emit,
  ) {
    if (state.lassoStartPosition == null) return;
    emit(state.copyWith(lassoCurrentPosition: event.position));
  }

  void _onEndLassoSelection(
    _EndLassoSelection event,
    Emitter<CanvasState> emit,
  ) {
    final lassoRect = state.lassoSelectionRect;
    if (lassoRect == null) return;
    final isMeaningfulDrag =
        DashboardCanvasDataUtils.isRectMeaningfulForSelection(
          rect: lassoRect,
          minDragDistance: DashboardConstants.lassoSelectionMinDragDistance,
        );

    if (!isMeaningfulDrag) {
      emit(
        state.copyWith(lassoStartPosition: null, lassoCurrentPosition: null),
      );
      return;
    }

    final selectedIds =
        DashboardCanvasDataUtils.resolveSelectedItemIdsByContentInRect(
          selectionRect: lassoRect,
          itemPositions: state.itemPositions,
          textItems: state.textItems,
          drawingStrokes: state.drawingStrokes,
          drawingShapes: state.drawingShapes,
          drawingStickers: state.drawingStickers,
          itemRotations: state.itemRotations,
        );

    emit(
      state.copyWith(
        selectedItemIds: selectedIds,
        lassoStartPosition: null,
        lassoCurrentPosition: null,
      ),
    );
  }

  void _onSelectItem(_SelectItem event, Emitter<CanvasState> emit) {
    if (event.itemId == null) {
      if (state.selectedItemIds.isEmpty &&
          state.lassoStartPosition == null &&
          state.lassoCurrentPosition == null) {
        return;
      }
      emit(
        state.copyWith(
          selectedItemIds: const {},
          lassoStartPosition: null,
          lassoCurrentPosition: null,
        ),
      );
      return;
    }

    final updatedSelection = event.multiSelect
        ? _handleMultiSelect(event.itemId!)
        : _handleSingleSelect(event.itemId!);
    if (setEquals(updatedSelection, state.selectedItemIds) &&
        state.lassoStartPosition == null &&
        state.lassoCurrentPosition == null) {
      return;
    }

    emit(
      state.copyWith(
        selectedItemIds: updatedSelection,
        lassoStartPosition: null,
        lassoCurrentPosition: null,
      ),
    );
  }

  void _onClearSelection(_ClearSelection event, Emitter<CanvasState> emit) {
    if (state.selectedItemIds.isEmpty &&
        state.lassoStartPosition == null &&
        state.lassoCurrentPosition == null) {
      return;
    }
    emit(
      state.copyWith(
        selectedItemIds: const {},
        lassoStartPosition: null,
        lassoCurrentPosition: null,
      ),
    );
  }

  void _onDragStarted(_DragStarted event, Emitter<CanvasState> emit) {
    _interactionStartSnapshot ??= _snapshotFromState(state);
    emit(
      state.copyWith(
        isDragging: true,
        lassoStartPosition: null,
        lassoCurrentPosition: null,
      ),
    );
  }

  void _onDragEnded(_DragEnded event, Emitter<CanvasState> emit) {
    final startSnapshot = _interactionStartSnapshot;
    _interactionStartSnapshot = null;
    if (startSnapshot == null) {
      emit(state.copyWith(isDragging: false));
      return;
    }

    final endSnapshot = _snapshotFromState(state);
    if (DashboardCanvasHistoryUtils.areCanvasItemsSnapshotsEqual(
      startSnapshot,
      endSnapshot,
    )) {
      emit(state.copyWith(isDragging: false));
      return;
    }

    final undoHistory = DashboardCanvasHistoryUtils.boundedCanvasHistory([
      ...state.undoHistory,
      startSnapshot,
    ]);
    emit(
      state.copyWith(
        isDragging: false,
        undoHistory: undoHistory,
        redoHistory: const [],
      ),
    );
  }

  void _onUpdateItemSize(_UpdateItemSize event, Emitter<CanvasState> emit) {
    final itemId = event.itemId;
    final currentPos = state.itemPositions[itemId] ?? Offset.zero;
    final rotationDegrees = state.itemRotations[itemId] ?? 0;

    final textIndex = state.textItems.indexWhere((t) => t.id == itemId);
    if (textIndex != -1) {
      final textItem = state.textItems[textIndex];
      final (
        newFontSize,
        newPos,
      ) = DashboardCanvasEditUtils.resizeTextItemFromHandle(
        textItem: textItem,
        currentPosition: currentPos,
        alignment: event.alignment,
        delta: event.delta,
        rotationDegrees: rotationDegrees,
      );

      final updatedTextItems = List<CanvasItem>.from(state.textItems);
      updatedTextItems[textIndex] = textItem.copyWith(fontSize: newFontSize);
      final updatedPositions = Map<String, Offset>.from(state.itemPositions);
      updatedPositions[itemId] = newPos;

      _emitWithHistory(
        emit,
        state.copyWith(
          textItems: updatedTextItems,
          itemPositions: updatedPositions,
        ),
      );
      return;
    }

    final shapeIndex = state.drawingShapes.indexWhere((s) => s.id == itemId);
    if (shapeIndex != -1) {
      final shape = state.drawingShapes[shapeIndex];

      final (newSize, newPos) = DashboardCanvasEditUtils.calculateResize(
        currentSize: Size(shape.width, shape.height),
        currentPosition: currentPos,
        alignment: event.alignment,
        delta: event.delta,
        rotationDegrees: rotationDegrees,
        keepAspectRatio: event.alignment.x != 0 && event.alignment.y != 0,
        minSize: DashboardCanvasEditUtils.minResizeSizeForShape(shape.shape),
      );
      final (
        boundedSize,
        boundedPos,
      ) = DashboardCanvasEditUtils.enforceConstrainedShapeResizeBounds(
        resizedSize: newSize,
        resizedPosition: newPos,
        alignment: event.alignment,
        shape: shape.shape,
        rotationDegrees: rotationDegrees,
      );

      final updatedShapes = List<DrawingShape>.from(state.drawingShapes);
      if (shape.shape == Shapes.arrow || shape.shape == Shapes.line) {
        final scaleX = shape.width == 0 ? 1.0 : boundedSize.width / shape.width;
        final scaleY = shape.height == 0
            ? 1.0
            : boundedSize.height / shape.height;
        updatedShapes[shapeIndex] = shape.copyWith(
          width: boundedSize.width,
          height: boundedSize.height,
          startPoint: Offset(
            shape.startPoint.dx * scaleX,
            shape.startPoint.dy * scaleY,
          ),
          endPoint: Offset(
            shape.endPoint.dx * scaleX,
            shape.endPoint.dy * scaleY,
          ),
        );
      } else {
        updatedShapes[shapeIndex] = shape.copyWith(
          width: boundedSize.width,
          height: boundedSize.height,
        );
      }

      final updatedPositions = Map<String, Offset>.from(state.itemPositions)
        ..[itemId] = boundedPos;

      _emitWithHistory(
        emit,
        state.copyWith(
          drawingShapes: updatedShapes,
          itemPositions: updatedPositions,
        ),
      );
      return;
    }

    final stickerIndex = state.drawingStickers.indexWhere(
      (s) => s.id == itemId,
    );
    if (stickerIndex != -1) {
      final sticker = state.drawingStickers[stickerIndex];

      final (newSize, newPos) = DashboardCanvasEditUtils.calculateResize(
        currentSize: Size(sticker.width, sticker.height),
        currentPosition: currentPos,
        alignment: event.alignment,
        delta: event.delta,
        rotationDegrees: rotationDegrees,
        keepAspectRatio: true,
      );

      final updatedStickers = List<DrawingSticker>.from(state.drawingStickers);
      updatedStickers[stickerIndex] = sticker.copyWith(
        width: newSize.width,
        height: newSize.height,
      );

      final updatedPositions = Map<String, Offset>.from(state.itemPositions)
        ..[itemId] = newPos;

      _emitWithHistory(
        emit,
        state.copyWith(
          drawingStickers: updatedStickers,
          itemPositions: updatedPositions,
        ),
      );
      return;
    }

    final strokeIndex = state.drawingStrokes.indexWhere((s) => s.id == itemId);
    if (strokeIndex != -1) {
      final stroke = state.drawingStrokes[strokeIndex];

      final (newSize, newPos) = DashboardCanvasEditUtils.calculateResize(
        currentSize: stroke.bounds.size,
        currentPosition: currentPos,
        alignment: event.alignment,
        delta: event.delta,
        rotationDegrees: rotationDegrees,
        keepAspectRatio: event.alignment.x != 0 && event.alignment.y != 0,
      );

      final updatedStrokes = List<DrawingStroke>.from(state.drawingStrokes);
      updatedStrokes[strokeIndex] = DashboardCanvasEditUtils.resizeStroke(
        stroke: stroke,
        newSize: newSize,
      );

      final updatedPositions = Map<String, Offset>.from(state.itemPositions)
        ..[itemId] = newPos;

      _emitWithHistory(
        emit,
        state.copyWith(
          drawingStrokes: updatedStrokes,
          itemPositions: updatedPositions,
        ),
      );
    }
  }

  void _onUpdateGroupItemsSize(
    _UpdateGroupItemsSize event,
    Emitter<CanvasState> emit,
  ) {
    final bounds = DashboardCanvasDataUtils.resolveGroupSelectionBounds(
      selectedItemIds: state.selectedItemIds,
      itemPositions: state.itemPositions,
      textItems: state.textItems,
      drawingStrokes: state.drawingStrokes,
      drawingShapes: state.drawingShapes,
      drawingStickers: state.drawingStickers,
      itemRotations: state.itemRotations,
    );
    if (bounds == null) return;

    // resolveGroupSelectionBounds returns canvas-space coordinates (it goes
    // through DashboardPositionUtils.centerRelativeToCanvas internally), but
    // state.itemPositions are center-relative. The anchor must be in the
    // same space as itemPositions for applyGroupScale's position formula, so
    // convert once here; width/height (used by computeRawGroupScaleFactor)
    // are identical in either space since the conversion is a pure
    // translation.
    final centerRelativeBounds = DashboardPositionUtils.canvasRectToCenterRelative(
      bounds,
    );

    final rawScaleFactor = DashboardCanvasGroupResizeUtils.computeRawGroupScaleFactor(
      bounds: centerRelativeBounds,
      alignment: event.alignment,
      delta: event.delta,
    );
    final scaleFactor = DashboardCanvasGroupResizeUtils.clampGroupScaleFactor(
      rawScaleFactor: rawScaleFactor,
      selectedItemIds: state.selectedItemIds,
      textItems: state.textItems,
      drawingStrokes: state.drawingStrokes,
      drawingShapes: state.drawingShapes,
      drawingStickers: state.drawingStickers,
    );
    final anchor = DashboardCanvasGroupResizeUtils.groupAnchorForAlignment(
      bounds: centerRelativeBounds,
      alignment: event.alignment,
    );

    final result = DashboardCanvasGroupResizeUtils.applyGroupScale(
      anchor: anchor,
      scaleFactor: scaleFactor,
      selectedItemIds: state.selectedItemIds,
      itemPositions: state.itemPositions,
      textItems: state.textItems,
      drawingStrokes: state.drawingStrokes,
      drawingShapes: state.drawingShapes,
      drawingStickers: state.drawingStickers,
    );

    _emitWithHistory(
      emit,
      state.copyWith(
        itemPositions: result.itemPositions,
        textItems: result.textItems,
        drawingShapes: result.drawingShapes,
        drawingStickers: result.drawingStickers,
        drawingStrokes: result.drawingStrokes,
      ),
    );
  }

  void _onRotateItemCounterClockwise(
    _RotateItemCounterClockwise event,
    Emitter<CanvasState> emit,
  ) {
    final itemExists =
        state.textItems.any((item) => item.id == event.itemId) ||
        state.drawingStrokes.any((item) => item.id == event.itemId) ||
        state.drawingShapes.any((item) => item.id == event.itemId) ||
        state.drawingStickers.any((item) => item.id == event.itemId);
    if (!itemExists) return;
    if (state.rotatingItemIds.contains(event.itemId)) return;

    final currentDegrees = state.itemRotations[event.itemId] ?? 0;
    final updatedRotations = Map<String, int>.from(state.itemRotations)
      ..[event.itemId] = DashboardCanvasRotationUtils.normalizeDegrees(
        currentDegrees + 90,
      );
    final updatedRotatingItemIds = Set<String>.from(state.rotatingItemIds)
      ..add(event.itemId);
    _emitWithHistory(
      emit,
      state.copyWith(
        itemRotations: updatedRotations,
        rotatingItemIds: updatedRotatingItemIds,
      ),
    );
  }

  void _onRotationDragStarted(
    _RotationDragStarted event,
    Emitter<CanvasState> emit,
  ) {
    emit(
      state.copyWith(
        rotationDragItemId: event.itemId,
        lassoStartPosition: null,
        lassoCurrentPosition: null,
      ),
    );
  }

  void _onRotationDragEnded(
    _RotationDragEnded event,
    Emitter<CanvasState> emit,
  ) {
    if (state.rotationDragItemId == null) return;
    emit(state.copyWith(rotationDragItemId: null));
  }

  void _onUnlockItemRotation(
    _UnlockItemRotation event,
    Emitter<CanvasState> emit,
  ) {
    if (!state.rotatingItemIds.contains(event.itemId)) return;
    final updatedRotatingItemIds = Set<String>.from(state.rotatingItemIds)
      ..remove(event.itemId);
    emit(state.copyWith(rotatingItemIds: updatedRotatingItemIds));
  }

  void _onUndo(_Undo event, Emitter<CanvasState> emit) {
    if (!state.canUndo) return;
    final previous = state.undoHistory.last;
    final currentSnapshot = _snapshotFromState(state);
    final remainingUndo = List<CanvasItemsSnapshot>.from(state.undoHistory)
      ..removeLast();
    final redoHistory = DashboardCanvasHistoryUtils.boundedCanvasHistory([
      currentSnapshot,
      ...state.redoHistory,
    ]);
    emit(
      _restoreSnapshot(state, previous).copyWith(
        undoHistory: remainingUndo,
        redoHistory: redoHistory,
        isDragging: false,
      ),
    );
  }

  void _onRedo(_Redo event, Emitter<CanvasState> emit) {
    if (!state.canRedo) return;
    final next = state.redoHistory.first;
    final currentSnapshot = _snapshotFromState(state);
    final remainingRedo = List<CanvasItemsSnapshot>.from(state.redoHistory)
      ..removeAt(0);
    final undoHistory = DashboardCanvasHistoryUtils.boundedCanvasHistory([
      ...state.undoHistory,
      currentSnapshot,
    ]);
    emit(
      _restoreSnapshot(state, next).copyWith(
        undoHistory: undoHistory,
        redoHistory: remainingRedo,
        isDragging: false,
      ),
    );
  }

  void _onResetView(_ResetView event, Emitter<CanvasState> emit) {
    emit(state.copyWith(viewResetRevision: state.viewResetRevision + 1));
  }

  /// Calculates new positions for the dragged item and all selected items
  Map<String, Offset> _calculateUpdatedPositions(_UpdateItemPosition event) {
    final currentPosition = state.itemPositions[event.itemId] ?? Offset.zero;
    final newPosition = currentPosition + event.delta;
    final updatedPositions = Map<String, Offset>.from(state.itemPositions)
      ..[event.itemId] = newPosition;

    if (_shouldMoveMultipleItems(event.itemId))
      _applyDeltaToSelectedItems(event.itemId, event.delta, updatedPositions);

    return updatedPositions;
  }

  /// Checks if we should move multiple items together
  bool _shouldMoveMultipleItems(String draggedItemId) =>
      state.selectedItemIds.length > 1 &&
      state.selectedItemIds.contains(draggedItemId);

  /// Applies the same delta to all selected items except the one being dragged
  void _applyDeltaToSelectedItems(
    String draggedItemId,
    Offset delta,
    Map<String, Offset> positions,
  ) {
    for (final selectedId in state.selectedItemIds) {
      if (selectedId != draggedItemId) {
        final selectedPos = state.itemPositions[selectedId] ?? Offset.zero;
        positions[selectedId] = selectedPos + delta;
      }
    }
  }

  /// Handles single-select mode: toggle if same item, otherwise select new item
  Set<String> _handleSingleSelect(String itemId) {
    final currentSelection = Set<String>.from(state.selectedItemIds);
    final isSameItemSelected =
        currentSelection.length == 1 && currentSelection.contains(itemId);

    return isSameItemSelected ? {} : {itemId};
  }

  /// Handles multi-select mode: toggle the item in/out of selection
  Set<String> _handleMultiSelect(String itemId) {
    final currentSelection = Set<String>.from(state.selectedItemIds);

    if (currentSelection.contains(itemId))
      currentSelection.remove(itemId);
    else
      currentSelection.add(itemId);

    return currentSelection;
  }

  void _emitWithHistory(Emitter<CanvasState> emit, CanvasState nextState) {
    // During drag/resize interactions we keep emitting live UI updates, but
    // history is committed once on drag end (start snapshot -> final snapshot).
    if (state.isDragging) {
      emit(nextState);
      return;
    }

    final before = _snapshotFromState(state);
    final after = _snapshotFromState(nextState);
    if (DashboardCanvasHistoryUtils.areCanvasItemsSnapshotsEqual(
      before,
      after,
    )) {
      emit(nextState);
      return;
    }
    final undoHistory = DashboardCanvasHistoryUtils.boundedCanvasHistory([
      ...state.undoHistory,
      before,
    ]);
    emit(nextState.copyWith(undoHistory: undoHistory, redoHistory: const []));
  }

  CanvasItemsSnapshot _snapshotFromState(CanvasState source) =>
      CanvasItemsSnapshot(
        itemPositions: Map<String, Offset>.from(source.itemPositions),
        itemRotations: Map<String, int>.from(source.itemRotations),
        textItems: _normalizeTextItemsWithPositions(
          source.textItems,
          source.itemPositions,
          source.itemRotations,
        ),
        drawingStrokes: List<DrawingStroke>.from(source.drawingStrokes),
        drawingShapes: List<DrawingShape>.from(source.drawingShapes),
        drawingStickers: List<DrawingSticker>.from(source.drawingStickers),
      );

  List<CanvasItem> _normalizeTextItemsWithPositions(
    List<CanvasItem> textItems,
    Map<String, Offset> itemPositions,
    Map<String, int> itemRotations,
  ) {
    return textItems
        .map((item) {
          final pos = itemPositions[item.id] ?? item.position;
          return item.copyWith(
            x: pos.dx,
            y: pos.dy,
            rotationQuarterTurns: itemRotations[item.id] ?? 0,
          );
        })
        .toList(growable: false);
  }

  CanvasState _restoreSnapshot(
    CanvasState source,
    CanvasItemsSnapshot snapshot,
  ) {
    final validSelectedIds = source.selectedItemIds
        .where(
          (id) =>
              snapshot.itemPositions.containsKey(id) ||
              snapshot.textItems.any((item) => item.id == id) ||
              snapshot.drawingStrokes.any((item) => item.id == id) ||
              snapshot.drawingShapes.any((item) => item.id == id) ||
              snapshot.drawingStickers.any((item) => item.id == id),
        )
        .toSet();
    return source.copyWith(
      itemPositions: snapshot.itemPositions,
      itemRotations: snapshot.itemRotations,
      textItems: snapshot.textItems,
      drawingStrokes: snapshot.drawingStrokes,
      drawingShapes: snapshot.drawingShapes,
      drawingStickers: snapshot.drawingStickers,
      selectedItemIds: validSelectedIds,
      editingTextItemId: null,
      selectAllTextItemId: null,
      activeStroke: null,
      activeShape: null,
      activeSticker: null,
      initialStartPoint: null,
      lassoStartPosition: null,
      lassoCurrentPosition: null,
    );
  }
}
