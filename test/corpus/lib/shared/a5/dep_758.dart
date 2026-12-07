import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class DashboardCanvas extends StatefulWidget {
  const DashboardCanvas({this.noteScrollController, super.key});

  /// When set, the canvas is anchored to the note Quill editor document and
  /// scrolls with [noteScrollController] instead of using free pan/zoom.
  final ScrollController? noteScrollController;

  bool get isNoteDocumentMode => noteScrollController != null;

  @override
  State<DashboardCanvas> createState() => DashboardCanvasState();
}

class DashboardCanvasState extends State<DashboardCanvas>
    with WidgetsBindingObserver {
  final TransformationController _transformationController =
      TransformationController();
  Set<String> _lastSelection = const {};
  Size _lastViewportSize = Size.zero;
  Matrix4? _transformBeforeKeyboardAdjustment;
  bool _hasKeyboardAdjustment = false;
  Timer? _editingViewportSyncDebounce;
  VoidCallback? _noteScrollListener;
  CanvasBloc? _canvasBloc;
  bool get _isNoteDocumentMode => widget.isNoteDocumentMode;

  Offset _noteCanvasPoint(Offset point) => _isNoteDocumentMode
      ? NoteCanvasGestureConstraints.clampCanvasPoint(context, point)
      : point;

  Offset _noteDragDelta(CanvasState state, String itemId, Offset delta) =>
      _isNoteDocumentMode
          ? NoteCanvasGestureConstraints.clampDragDelta(
              context,
              state,
              itemId,
              delta,
            )
          : delta;

  Offset _noteResizeDelta(
    CanvasState state,
    String itemId,
    Alignment alignment,
    Offset delta,
  ) =>
      _isNoteDocumentMode
          ? NoteCanvasGestureConstraints.clampResizeDelta(
              context,
              state,
              itemId,
              alignment,
              delta,
            )
          : delta;

  String? _resolveTopMostItemIdAtTap(Offset position) {
    final canvasState = context.read<CanvasBloc>().state;
    return DashboardCanvasDataUtils.resolveTopMostItemIdAtPosition(
      position: position,
      hitRadius: DashboardConstants.canvasTapSelectionHitRadius,
      itemPositions: canvasState.itemPositions,
      textItems: canvasState.textItems,
      drawingStrokes: canvasState.drawingStrokes,
      drawingShapes: canvasState.drawingShapes,
      drawingStickers: canvasState.drawingStickers,
      itemRotations: canvasState.itemRotations,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _transformationController.addListener(_onTransformationChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isNoteDocumentMode) {
        _applyNoteDocumentTransform();
      } else {
        DashboardPositionUtils.centerCanvas(context, _transformationController);
        _emitVisibleCanvasRect();
      }
    });

    final noteScrollController = widget.noteScrollController;
    if (noteScrollController != null) {
      _noteScrollListener = _applyNoteDocumentTransform;
      noteScrollController.addListener(_noteScrollListener!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _canvasBloc = context.read<CanvasBloc>();
  }

  /// Re-applies the note document scroll transform from [ScrollController.offset].
  void syncNoteDocumentScroll() => _applyNoteDocumentTransform();

  void _applyNoteDocumentTransform() {
    if (!mounted || _lastViewportSize == Size.zero) return;
    final scrollOffset = widget.noteScrollController?.hasClients ?? false
        ? widget.noteScrollController!.offset
        : 0.0;
    _transformationController.value = NoteCanvasCoordinates.documentTransform(
      scrollOffset: scrollOffset,
    );
    _emitVisibleCanvasRect();
  }

  void _onTransformationChanged() {
    if (!mounted) return;
    CanvasToolPopupController.refresh();
    final matrix = _transformationController.value;
    final scale = matrix.getMaxScaleOnAxis();
    final canvasBloc = _canvasBloc;
    if (canvasBloc == null || canvasBloc.isClosed) return;
    canvasBloc.add(CanvasEvent.setZoom(scale));
    _emitVisibleCanvasRect();
  }

  void _onViewportSizeChanged(Size size) {
    if (size == Size.zero || size == _lastViewportSize) return;
    _lastViewportSize = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_isNoteDocumentMode) {
        _applyNoteDocumentTransform();
      } else {
        _emitVisibleCanvasRect();
        _syncEditingTextIntoVisibleViewport();
      }
    });
  }

  @override
  void didChangeMetrics() {
    if (_isNoteDocumentMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _applyNoteDocumentTransform();
      });
      return;
    }
    _scheduleEditingViewportSync();
  }

  void _scheduleEditingViewportSync() {
    _editingViewportSyncDebounce?.cancel();
    _editingViewportSyncDebounce = Timer(const Duration(milliseconds: 90), () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncEditingTextIntoVisibleViewport();
      });
    });
  }

  void _syncEditingTextIntoVisibleViewport() {
    if (_isNoteDocumentMode) return;
    if (!mounted || _lastViewportSize == Size.zero) return;
    final canvasState = context.read<CanvasBloc>().state;
    final editingTextId = canvasState.editingTextItemId;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    if (editingTextId == null || keyboardInset <= 0) {
      _restoreTransformAfterKeyboardAdjustment();
      return;
    }

    final centerRelativePosition = canvasState.itemPositions[editingTextId];
    if (centerRelativePosition == null) return;
    final baseTransform =
        _hasKeyboardAdjustment && _transformBeforeKeyboardAdjustment != null
            ? _transformBeforeKeyboardAdjustment!
            : _transformationController.value;
    final mode = context.read<DashboardModeBloc>().state.selectedMode;
    final selectedTool = context.read<DrawingToolsBloc>().state.selectedTool;
    final isOptionsBarVisible = mode.isSingleSelectMode &&
        (selectedTool.isPencil ||
            selectedTool.isShapes ||
            selectedTool.isStickers);
    final optionsHeight = selectedTool.isStickers
        ? DashboardConstants.stickerOptionsBarHeight
        : DashboardConstants.drawingToolsOptionsHeight;
    final extraBottomReservedHeight = isOptionsBarVisible
        ? DashboardConstants.drawingToolsOptionsGap + optionsHeight
        : 0.0;
    final dy = DashboardPositionUtils.resolveEditingTextViewportPanDelta(
      transformation: baseTransform,
      centerRelativeTextPosition: centerRelativePosition,
      viewportSize: _lastViewportSize,
      extraBottomReservedHeight: extraBottomReservedHeight,
    );
    if (!_hasKeyboardAdjustment) {
      _transformBeforeKeyboardAdjustment = Matrix4.copy(baseTransform);
      _hasKeyboardAdjustment = true;
    }
    if (dy == 0) {
      _transformationController.value = Matrix4.copy(baseTransform);
      _transformBeforeKeyboardAdjustment = null;
      _hasKeyboardAdjustment = false;
      _emitVisibleCanvasRect();
      return;
    }
    _transformationController.value = Matrix4.copy(baseTransform)
      ..translateByDouble(0, dy, 0, 1);
    _emitVisibleCanvasRect();
  }

  void _restoreTransformAfterKeyboardAdjustment() {
    if (_isNoteDocumentMode) {
      _applyNoteDocumentTransform();
      return;
    }
    if (!_hasKeyboardAdjustment) return;
    final previous = _transformBeforeKeyboardAdjustment;
    _transformBeforeKeyboardAdjustment = null;
    _hasKeyboardAdjustment = false;
    if (previous == null) return;
    _transformationController.value = Matrix4.copy(previous);
    _emitVisibleCanvasRect();
  }

  void _emitVisibleCanvasRect() {
    if (!mounted || _lastViewportSize == Size.zero) return;
    final canvasBloc = _canvasBloc;
    if (canvasBloc == null || canvasBloc.isClosed) return;
    final visibleCanvasRect = DashboardPositionUtils.resolveVisibleCanvasRect(
      transformation: _transformationController.value,
      viewportSize: _lastViewportSize,
    );
    canvasBloc.add(
      CanvasEvent.updateVisibleCanvasRect(visibleCanvasRect: visibleCanvasRect),
    );
  }

  void _applyCanvasEditOptionPatches(
    BuildContext context,
    CanvasEditOptionsState state,
  ) {
    final canvasBloc = context.read<CanvasBloc>();
    final canvasState = canvasBloc.state;
    final strokePatch = state.patch;
    final shapePatch = state.shapePatch;
    final stickerPatch = state.stickerPatch;
    final textPatch = state.textPatch;

    final shouldBatchAsSingleHistoryStep =
        DashboardCanvasHistoryUtils.shouldBatchCanvasEditPatchHistory(
      currentStrokeCount: canvasState.drawingStrokes.length,
      patchedStrokeCount: strokePatch?.strokes.length,
      currentShapeCount: canvasState.drawingShapes.length,
      patchedShapeCount: shapePatch?.shapes.length,
      currentStickerCount: canvasState.drawingStickers.length,
      patchedStickerCount: stickerPatch?.stickers.length,
      currentTextCount: canvasState.textItems.length,
      patchedTextCount: textPatch?.textItems.length,
    );
    if (shouldBatchAsSingleHistoryStep) {
      canvasBloc.add(const CanvasEvent.dragStarted());
    }

    if (strokePatch != null) {
      DashboardCanvasHistoryUtils.applyCanvasCollectionPatch(
        currentCount: canvasState.drawingStrokes.length,
        nextCount: strokePatch.strokes.length,
        applyCollectionBeforePositionsOnDeletion: true,
        hasPositionsPatch: strokePatch.positions != null,
        applyCollectionPatch: () => canvasBloc.add(
          CanvasEvent.setDrawingStrokes(strokes: strokePatch.strokes),
        ),
        applyPositionsPatch: () => canvasBloc.add(
          CanvasEvent.setItemPositions(itemPositions: strokePatch.positions!),
        ),
        applySelectionPatch: strokePatch.selectedItemIds == null
            ? null
            : () => canvasBloc.add(
                  CanvasEvent.setSelectedItemIds(
                    selectedItemIds: strokePatch.selectedItemIds!,
                  ),
                ),
      );
      if (strokePatch.rotations != null) {
        canvasBloc.add(
          CanvasEvent.setItemRotations(itemRotations: strokePatch.rotations!),
        );
      }
    }

    if (shapePatch != null) {
      DashboardCanvasHistoryUtils.applyCanvasCollectionPatch(
        currentCount: canvasState.drawingShapes.length,
        nextCount: shapePatch.shapes.length,
        applyCollectionBeforePositionsOnDeletion: true,
        hasPositionsPatch: shapePatch.positions != null,
        applyCollectionPatch: () => canvasBloc.add(
          CanvasEvent.setDrawingShapes(shapes: shapePatch.shapes),
        ),
        applyPositionsPatch: () => canvasBloc.add(
          CanvasEvent.setItemPositions(itemPositions: shapePatch.positions!),
        ),
        applySelectionPatch: shapePatch.selectedItemIds == null
            ? null
            : () => canvasBloc.add(
                  CanvasEvent.setSelectedItemIds(
                    selectedItemIds: shapePatch.selectedItemIds!,
                  ),
                ),
      );
      if (shapePatch.rotations != null) {
        canvasBloc.add(
          CanvasEvent.setItemRotations(itemRotations: shapePatch.rotations!),
        );
      }
    }

    if (textPatch != null) {
      DashboardCanvasHistoryUtils.applyCanvasCollectionPatch(
        currentCount: canvasState.textItems.length,
        nextCount: textPatch.textItems.length,
        applyCollectionBeforePositionsOnDeletion: false,
        hasPositionsPatch: textPatch.positions != null,
        applyCollectionPatch: () => canvasBloc.add(
          CanvasEvent.setTextItems(textItems: textPatch.textItems),
        ),
        applyPositionsPatch: () => canvasBloc.add(
          CanvasEvent.setItemPositions(itemPositions: textPatch.positions!),
        ),
        applySelectionPatch: textPatch.selectedItemIds == null
            ? null
            : () => canvasBloc.add(
                  CanvasEvent.setSelectedItemIds(
                    selectedItemIds: textPatch.selectedItemIds!,
                  ),
                ),
      );
      if (textPatch.rotations != null) {
        canvasBloc.add(
          CanvasEvent.setItemRotations(itemRotations: textPatch.rotations!),
        );
      }
    }

    if (stickerPatch != null) {
      DashboardCanvasHistoryUtils.applyCanvasCollectionPatch(
        currentCount: canvasState.drawingStickers.length,
        nextCount: stickerPatch.stickers.length,
        applyCollectionBeforePositionsOnDeletion: true,
        hasPositionsPatch: stickerPatch.positions != null,
        applyCollectionPatch: () => canvasBloc.add(
          CanvasEvent.setCanvasStickers(stickers: stickerPatch.stickers),
        ),
        applyPositionsPatch: () => canvasBloc.add(
          CanvasEvent.setItemPositions(itemPositions: stickerPatch.positions!),
        ),
        applySelectionPatch: stickerPatch.selectedItemIds == null
            ? null
            : () => canvasBloc.add(
                  CanvasEvent.setSelectedItemIds(
                    selectedItemIds: stickerPatch.selectedItemIds!,
                  ),
                ),
      );
      if (stickerPatch.rotations != null) {
        canvasBloc.add(
          CanvasEvent.setItemRotations(itemRotations: stickerPatch.rotations!),
        );
      }
    }

    if (shouldBatchAsSingleHistoryStep) {
      canvasBloc.add(const CanvasEvent.dragEnded());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _editingViewportSyncDebounce?.cancel();

    final noteScrollListener = _noteScrollListener;
    final noteScrollController = widget.noteScrollController;
    if (noteScrollListener != null && noteScrollController != null) {
      noteScrollController.removeListener(noteScrollListener);
    }
    _noteScrollListener = null;

    // Remove before disposing the controller so transform updates during teardown
    // do not call back into [_onTransformationChanged] / [_emitVisibleCanvasRect].
    _transformationController.removeListener(_onTransformationChanged);

    CanvasToolPopupController.hide();
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _onViewportSizeChanged(constraints.biggest);
        return Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => MultiBlocListener(
                listeners: [
                  BlocListener<CanvasBloc, CanvasState>(
                    listenWhen: (previous, current) =>
                        previous.viewResetRevision != current.viewResetRevision,
                    listener: (context, state) {
                      if (_isNoteDocumentMode) {
                        _applyNoteDocumentTransform();
                      } else {
                        DashboardPositionUtils.centerCanvas(
                          context,
                          _transformationController,
                        );
                        _emitVisibleCanvasRect();
                      }
                    },
                  ),
                  BlocListener<CanvasEditOptionsBloc, CanvasEditOptionsState>(
                    listenWhen: (previous, current) =>
                        previous.revision != current.revision &&
                        (current.patch != null ||
                            current.shapePatch != null ||
                            current.stickerPatch != null ||
                            current.textPatch != null),
                    listener: _applyCanvasEditOptionPatches,
                  ),
                  BlocListener<CanvasBloc, CanvasState>(
                    listenWhen: (previous, current) =>
                        previous.selectedItemIds != current.selectedItemIds ||
                        previous.textItems != current.textItems ||
                        previous.drawingStrokes != current.drawingStrokes ||
                        previous.drawingShapes != current.drawingShapes ||
                        previous.drawingStickers != current.drawingStickers,
                    listener: (context, state) {
                      final currentSelection = Set<String>.from(
                        state.selectedItemIds,
                      );
                      final selectionChanged = !setEquals(
                        _lastSelection,
                        currentSelection,
                      );
                      _lastSelection = currentSelection;

                      final selectedIds = state.selectedItemIds;
                      final hasTopBarForSelection = selectedIds.length == 1 &&
                          (state.textItems.any(
                                (item) => selectedIds.contains(item.id),
                              ) ||
                              state.drawingStrokes.any(
                                (item) => selectedIds.contains(item.id),
                              ) ||
                              state.drawingShapes.any(
                                (item) => selectedIds.contains(item.id),
                              ) ||
                              state.drawingStickers.any(
                                (item) => selectedIds.contains(item.id),
                              ));
                      final hasSingleSelection = selectedIds.length == 1;
                      final shouldHideForSelectionChange = selectionChanged;
                      final shouldHideForInvalidSelection = !selectionChanged &&
                          !hasTopBarForSelection &&
                          !hasSingleSelection;
                      if (shouldHideForSelectionChange ||
                          shouldHideForInvalidSelection) {
                        CanvasToolPopupController.hide();
                        return;
                      }
                    },
                  ),
                  BlocListener<CanvasBloc, CanvasState>(
                    listenWhen: (previous, current) =>
                        previous.editingTextItemId != current.editingTextItemId,
                    listener: (_, state) {
                      if (state.editingTextItemId == null) {
                        _restoreTransformAfterKeyboardAdjustment();
                        return;
                      }
                      _scheduleEditingViewportSync();
                    },
                  ),
                  BlocListener<DrawingToolsBloc, DrawingToolsState>(
                    listenWhen: (previous, current) =>
                        previous.selectedTool != current.selectedTool,
                    listener: (_, __) {
                      final editingTextId =
                          context.read<CanvasBloc>().state.editingTextItemId;
                      if (editingTextId == null) return;
                      _scheduleEditingViewportSync();
                    },
                  ),
                ],
                child: CanvasInteractiveViewer(
                  transformationController: _transformationController,
                  noteScrollController: widget.noteScrollController,
                  width: DashboardConstants.canvasWidth,
                  height: DashboardConstants.canvasHeight,
                  onLassoStart: (position) => context.read<CanvasBloc>().add(
                        CanvasEvent.startLassoSelection(
                          position: _noteCanvasPoint(position),
                        ),
                      ),
                  onLassoUpdate: (position) => context.read<CanvasBloc>().add(
                        CanvasEvent.updateLassoSelection(
                          position: _noteCanvasPoint(position),
                        ),
                      ),
                  onLassoEnd: () => context.read<CanvasBloc>().add(
                        const CanvasEvent.endLassoSelection(),
                      ),
                  onCanvasTap: (position) {
                    final canvasState = context.read<CanvasBloc>().state;
                    final selectedId = canvasState.singleSelectedItemId;
                    final snapshot = canvasState.canvasItemsSnapshot;
                    final selectedBounds = selectedId == null
                        ? null
                        : DashboardCanvasSelectionUtils.itemBounds(
                            snapshot,
                            selectedId,
                            inflateShapeBorder: false,
                          );
                    if (selectedId != null &&
                        selectedBounds != null &&
                        DashboardPositionUtils.canvasTapHitsRotateButton(
                          canvasPosition: position,
                          contentBounds: selectedBounds,
                          canvasScale: canvasState.scale,
                          rotationDegrees: DashboardCanvasSelectionUtils
                              .overlayAnchorRotationDegrees(
                            snapshot,
                            selectedId,
                            rotatingItemIds: canvasState.rotatingItemIds,
                          ),
                        )) {
                      return;
                    }
                    final hitItemId = _resolveTopMostItemIdAtTap(position);
                    if (hitItemId != null) {
                      context.read<CanvasBloc>().add(
                            CanvasEvent.selectItem(
                              itemId: hitItemId,
                              multiSelect: false,
                            ),
                          );
                      return;
                    }
                    final mode =
                        context.read<DashboardModeBloc>().state.selectedMode;
                    final selectedTool =
                        context.read<DrawingToolsBloc>().state.selectedTool;
                    if (mode.isSingleSelectMode && selectedTool.isText) {
                      final sheetId =
                          DashboardSheetUtils.resolveCanvasSheetId(context);
                      context.read<CanvasBloc>().add(
                            CanvasEvent.addTextItem(
                              sheetId: sheetId,
                              label: context.l10n.canvasTextPlaceholder,
                              position:
                                  DashboardPositionUtils.canvasToCenterRelative(
                                _noteCanvasPoint(position),
                              ),
                            ),
                          );
                      context.read<DrawingToolsBloc>().add(
                            const DrawingToolsEvent.clearTool(),
                          );
                      return;
                    }

                    CanvasToolPopupController.hide();
                    FocusManager.instance.primaryFocus?.unfocus();
                    context.read<CanvasBloc>().add(
                          const CanvasEvent.clearSelection(),
                        );
                  },
                  child: CanvasContentStack(
                    onDragUpdate: (itemId, delta) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasBloc>().add(
                            CanvasEvent.updateItemPosition(
                              itemId: itemId,
                              delta: _noteDragDelta(canvasState, itemId, delta),
                            ),
                          );
                    },
                    onDragStarted: () {
                      final canvasBloc = context.read<CanvasBloc>()
                        ..add(const CanvasEvent.dragStarted());
                      if (_isNoteDocumentMode) {
                        NoteCanvasGestureConstraints.fitSelectedItemsIntoBounds(
                          context,
                          canvasBloc,
                        );
                      }
                    },
                    onDragEnded: () {
                      context.read<CanvasBloc>().add(
                            const CanvasEvent.dragEnded(),
                          );
                    },
                    onTextEditRequested: (itemId) => context
                        .read<CanvasBloc>()
                        .add(CanvasEvent.startEditingTextItem(itemId: itemId)),
                    onTextEditingFinished: (_) {
                      context.read<CanvasBloc>().add(
                            const CanvasEvent.finishEditingTextItem(),
                          );
                      final selectedTool =
                          context.read<DrawingToolsBloc>().state.selectedTool;
                      if (selectedTool.isText) {
                        context.read<DrawingToolsBloc>().add(
                              const DrawingToolsEvent.clearTool(),
                            );
                      }
                    },
                    onTextLabelSubmitted: (itemId, value) =>
                        context.read<CanvasBloc>().add(
                              CanvasEvent.updateTextItemLabel(
                                itemId: itemId,
                                label: value,
                              ),
                            ),
                    onTextColorChanged: (itemId, color) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              textColor: color,
                            ),
                          );
                    },
                    onTextFontChanged: (itemId, fontOption) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              fontOption: fontOption,
                            ),
                          );
                    },
                    onTextFontSizeChanged: (itemId, fontSizeOption) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              fontSizeOption: fontSizeOption,
                            ),
                          );
                    },
                    onTextBoldChanged: (itemId, {required value}) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              isBold: value,
                            ),
                          );
                    },
                    onTextItalicChanged: (itemId, {required value}) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              isItalic: value,
                            ),
                          );
                    },
                    onTextUnderlineChanged: (itemId, {required value}) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              isUnderline: value,
                            ),
                          );
                    },
                    onTextStrikeThroughChanged: (itemId, {required value}) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              isStrikeThrough: value,
                            ),
                          );
                    },
                    onTextAlignChanged: (itemId, align) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateTextStyleRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              textAlign: align,
                            ),
                          );
                    },
                    onTextDuplicated: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.duplicateTextRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              itemRotations: canvasState.itemRotations,
                            ),
                          );
                    },
                    onTextDeleted: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.deleteTextRequested(
                              itemId: itemId,
                              textItems: canvasState.textItems,
                              itemPositions: canvasState.itemPositions,
                              selectedItemIds: canvasState.selectedItemIds,
                            ),
                          );
                    },
                    onStrokeColorChanged: (itemId, color) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateStrokeStyleRequested(
                              itemId: itemId,
                              strokes: canvasState.drawingStrokes,
                              itemPositions: canvasState.itemPositions,
                              color: color,
                            ),
                          );
                    },
                    onStrokeThicknessChanged: (itemId, thickness) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateStrokeStyleRequested(
                              itemId: itemId,
                              strokes: canvasState.drawingStrokes,
                              itemPositions: canvasState.itemPositions,
                              thickness: thickness,
                            ),
                          );
                    },
                    onStrokeDuplicated: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.duplicateStrokeRequested(
                              itemId: itemId,
                              strokes: canvasState.drawingStrokes,
                              itemPositions: canvasState.itemPositions,
                              itemRotations: canvasState.itemRotations,
                            ),
                          );
                    },
                    onStrokeDeleted: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.deleteStrokeRequested(
                              itemId: itemId,
                              strokes: canvasState.drawingStrokes,
                              itemPositions: canvasState.itemPositions,
                              selectedItemIds: canvasState.selectedItemIds,
                            ),
                          );
                    },
                    onShapeFillColorChanged: (itemId, color) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateShapeStyleRequested(
                              itemId: itemId,
                              shapes: canvasState.drawingShapes,
                              itemPositions: canvasState.itemPositions,
                              fillColor: color,
                            ),
                          );
                    },
                    onShapeBorderColorChanged: (itemId, color) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.updateShapeStyleRequested(
                              itemId: itemId,
                              shapes: canvasState.drawingShapes,
                              itemPositions: canvasState.itemPositions,
                              borderColor: color,
                            ),
                          );
                    },
                    onShapeDuplicated: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.duplicateShapeRequested(
                              itemId: itemId,
                              shapes: canvasState.drawingShapes,
                              itemPositions: canvasState.itemPositions,
                              itemRotations: canvasState.itemRotations,
                            ),
                          );
                    },
                    onShapeDeleted: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.deleteShapeRequested(
                              itemId: itemId,
                              shapes: canvasState.drawingShapes,
                              itemPositions: canvasState.itemPositions,
                              selectedItemIds: canvasState.selectedItemIds,
                            ),
                          );
                    },
                    onStickerDuplicated: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.duplicateStickerRequested(
                              itemId: itemId,
                              stickers: canvasState.drawingStickers,
                              itemPositions: canvasState.itemPositions,
                              itemRotations: canvasState.itemRotations,
                            ),
                          );
                    },
                    onStickerDeleted: (itemId) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasEditOptionsBloc>().add(
                            CanvasEditOptionsEvent.deleteStickerRequested(
                              itemId: itemId,
                              stickers: canvasState.drawingStickers,
                              itemPositions: canvasState.itemPositions,
                              selectedItemIds: canvasState.selectedItemIds,
                            ),
                          );
                    },
                    onResizeUpdate: (itemId, alignment, delta) {
                      final canvasState = context.read<CanvasBloc>().state;
                      context.read<CanvasBloc>().add(
                            CanvasEvent.updateItemSize(
                              itemId: itemId,
                              alignment: alignment,
                              delta: _noteResizeDelta(
                                canvasState,
                                itemId,
                                alignment,
                                delta,
                              ),
                            ),
                          );
                    },
                    onResizeStarted: () {
                      final canvasBloc = context.read<CanvasBloc>()
                        ..add(const CanvasEvent.dragStarted());
                      if (_isNoteDocumentMode) {
                        NoteCanvasGestureConstraints.fitSelectedItemsIntoBounds(
                          context,
                          canvasBloc,
                        );
                      }
                    },
                    onResizeEnded: () {
                      context.read<CanvasBloc>().add(
                            const CanvasEvent.dragEnded(),
                          );
                    },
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
