import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DashboardWidgetsBloc
    extends SafeBloc<DashboardWidgetsEvent, DashboardWidgetsState> {
  DashboardWidgetsBloc({required IDashboardRepository dashboardRepository})
    : _dashboardRepository = dashboardRepository,
      super(DashboardWidgetsState.initial()) {
    on<_LoadRequested>(_onLoadRequested);
    on<_SlotTappedForSelection>(_onSlotTappedForSelection);
    on<_SelectWidget>(_onSelectWidget);
    on<_ClearTargetSlot>(_onClearTargetSlot);
    on<_RemoveWidget>(_onRemoveWidget);
    on<_DragStarted>(_onDragStarted);
    on<_DragPointerMoved>(_onDragPointerMoved);
    on<_DragDropped>(_onDragDropped);
    on<_DragEnded>(_onDragEnded);
    on<_MoveWidget>(_onMoveWidget);
    on<_ResizeWidget>(_onResizeWidget);
    on<_ResizeDragStarted>(_onResizeDragStarted);
    on<_ResizeDragPointerMoved>(_onResizeDragPointerMoved);
    on<_ResizeDragEnded>(_onResizeDragEnded);
    add(const DashboardWidgetsEvent.loadRequested());
  }

  final IDashboardRepository _dashboardRepository;

  Future<void> _onLoadRequested(
    _LoadRequested event,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: state.slots.every((slot) => slot.isEmpty)
            ? LoadingStatus.loading
            : LoadingStatus.loaded,
        failure: null,
      ),
    );

    final result = await _dashboardRepository.getDashboardWidgets();
    result.fold(
      (failure) =>
          emit(state.copyWith(status: LoadingStatus.error, failure: failure)),
      (slots) => emit(
        state.copyWith(
          status: LoadingStatus.loaded,
          slots: slots,
          failure: null,
        ),
      ),
    );
  }

  void _onSlotTappedForSelection(
    _SlotTappedForSelection event,
    Emitter<DashboardWidgetsState> emit,
  ) {
    emit(state.copyWith(targetSlotIndex: event.slotIndex));
  }

  Future<void> _onSelectWidget(
    _SelectWidget event,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    final targetIndex = state.targetSlotIndex;
    if (targetIndex == null ||
        targetIndex < 0 ||
        targetIndex >= state.slots.length) {
      return;
    }

    final targetSlot = state.slots[targetIndex];
    final calendarSmallVariant = event.type == DashboardWidgetType.calendar
        ? targetSlot.size.calendarVariantForPlacement(
            event.previewCalendarVariant,
          )
        : DashboardCalendarSmallVariant.events;

    final updatedSlots = List<DashboardWidgetSlot>.from(state.slots);
    updatedSlots[targetIndex] = targetSlot.copyWith(
      type: event.type,
      calendarSmallVariant: calendarSmallVariant,
    );

    emit(
      state.copyWith(
        slots: updatedSlots,
        targetSlotIndex: null,
        status: LoadingStatus.loaded,
        failure: null,
      ),
    );

    final result = await _dashboardRepository.syncDashboardWidgets(
      updatedSlots,
    );
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (success) =>
          emit(state.copyWith(status: LoadingStatus.loaded, failure: null)),
    );
  }

  void _onClearTargetSlot(
    _ClearTargetSlot event,
    Emitter<DashboardWidgetsState> emit,
  ) {
    if (state.targetSlotIndex == null) return;
    emit(state.copyWith(targetSlotIndex: null));
  }

  void _onDragStarted(_DragStarted event, Emitter<DashboardWidgetsState> emit) {
    _emitResizeSessionCleared(emit);
    final isDragSourceSmall =
        state.slots[event.slotIndex].size == DashboardWidgetSize.small;
    final indicator = DashboardWidgetMoveUtils.dropIndicator(
      slots: state.slots,
      localPosition: event.localPosition,
      isDragSourceSmall: isDragSourceSmall,
    );
    emit(
      state.copyWith(
        dragSourceSlotIndex: event.slotIndex,
        dragLocalPosition: event.localPosition,
        dragAnchorOffset: event.anchorOffset,
        hoverDropSlotIndex: indicator?.slotIndex,
        hoverDropZone: indicator?.zone,
      ),
    );
  }

  void _onDragPointerMoved(
    _DragPointerMoved event,
    Emitter<DashboardWidgetsState> emit,
  ) {
    final dragSourceSlotIndex = state.dragSourceSlotIndex;
    if (dragSourceSlotIndex == null) return;

    final isDragSourceSmall =
        state.slots[dragSourceSlotIndex].size == DashboardWidgetSize.small;
    final indicator = DashboardWidgetMoveUtils.dropIndicator(
      slots: state.slots,
      localPosition: event.localPosition,
      isDragSourceSmall: isDragSourceSmall,
    );
    emit(
      state.copyWith(
        dragLocalPosition: event.localPosition,
        hoverDropSlotIndex: indicator?.slotIndex,
        hoverDropZone: indicator?.zone,
      ),
    );
  }

  Future<void> _onDragDropped(
    _DragDropped event,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    final updatedSlots = DashboardWidgetMoveUtils.resolveDragDrop(
      slots: state.slots,
      dragSourceIndex: state.dragSourceSlotIndex,
      localDropPosition: event.localPosition,
    );

    _emitDragSessionCleared(emit);
    if (updatedSlots == null) return;

    await _persistSlots(updatedSlots, emit);
  }

  void _onDragEnded(_DragEnded event, Emitter<DashboardWidgetsState> emit) {
    if (state.dragSourceSlotIndex == null) return;
    _emitDragSessionCleared(emit);
  }

  void _emitDragSessionCleared(Emitter<DashboardWidgetsState> emit) {
    emit(
      state.copyWith(
        dragSourceSlotIndex: null,
        dragLocalPosition: null,
        dragAnchorOffset: null,
        hoverDropSlotIndex: null,
        hoverDropZone: null,
      ),
    );
  }

  void _onResizeDragStarted(
    _ResizeDragStarted event,
    Emitter<DashboardWidgetsState> emit,
  ) {
    _emitDragSessionCleared(emit);
    final cell = DashboardWidgetLayoutUtils.layoutSlots(state.slots)
        .firstWhere((c) => c.slotIndex == event.slotIndex);
    final originRect = DashboardWidgetLayoutUtils.slotRectForCell(cell);
    final cornerAnchor = DashboardWidgetResizeUtils.cornerAnchor(
      originRect,
      event.corner,
    );
    emit(
      state.copyWith(
        resizeSourceSlotIndex: event.slotIndex,
        resizeCorner: event.corner,
        resizeLocalPosition: event.localPosition,
        resizePointerOffset: event.localPosition - cornerAnchor,
      ),
    );
  }

  void _onResizeDragPointerMoved(
    _ResizeDragPointerMoved event,
    Emitter<DashboardWidgetsState> emit,
  ) {
    if (state.resizeSourceSlotIndex == null) return;
    emit(state.copyWith(resizeLocalPosition: event.localPosition));
  }

  Future<void> _onResizeDragEnded(
    _ResizeDragEnded event,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    final slotIndex = state.resizeSourceSlotIndex;
    final corner = state.resizeCorner;
    final pointerOffset = state.resizePointerOffset;
    if (slotIndex == null || corner == null || pointerOffset == null) return;

    final localPosition = event.localPosition ?? state.resizeLocalPosition;
    _emitResizeSessionCleared(emit);

    if (localPosition == null) return;

    final evaluation = DashboardWidgetResizeUtils.evaluateResizeSession(
      slots: state.slots,
      slotIndex: slotIndex,
      corner: corner,
      localPosition: localPosition,
      pointerOffset: pointerOffset,
    );

    if (!evaluation.isThresholdReached || !evaluation.isAvailable) {
      return;
    }

    await _applyResize(
      slotIndex,
      grow: evaluation.isGrowing,
      corner: corner,
      emit: emit,
    );
  }

  void _emitResizeSessionCleared(Emitter<DashboardWidgetsState> emit) {
    emit(
      state.copyWith(
        resizeSourceSlotIndex: null,
        resizeCorner: null,
        resizeLocalPosition: null,
        resizePointerOffset: null,
      ),
    );
  }

  Future<void> _onMoveWidget(
    _MoveWidget event,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    if (!DashboardWidgetMoveUtils.canMove(
      slots: state.slots,
      fromIndex: event.fromIndex,
      toIndex: event.toIndex,
    )) {
      _emitDragSessionCleared(emit);
      return;
    }

    await _applyMove(event.fromIndex, event.toIndex, emit);
  }

  Future<void> _applyMove(
    int fromIndex,
    int toIndex,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    final updatedSlots = DashboardWidgetMoveUtils.applyMove(
      slots: state.slots,
      fromIndex: fromIndex,
      toIndex: toIndex,
    );
    await _persistSlots(updatedSlots, emit);
  }

  Future<void> _persistSlots(
    List<DashboardWidgetSlot> updatedSlots,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    emit(
      state.copyWith(
        slots: updatedSlots,
        dragSourceSlotIndex: null,
        dragLocalPosition: null,
        dragAnchorOffset: null,
        hoverDropSlotIndex: null,
        hoverDropZone: null,
        targetSlotIndex: null,
        status: LoadingStatus.loaded,
        failure: null,
      ),
    );

    final result = await _dashboardRepository.syncDashboardWidgets(
      updatedSlots,
    );
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (success) =>
          emit(state.copyWith(status: LoadingStatus.loaded, failure: null)),
    );
  }

  Future<void> _onResizeWidget(
    _ResizeWidget event,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    if (!DashboardWidgetResizeUtils.canResize(
      slots: state.slots,
      slotIndex: event.slotIndex,
      grow: event.grow,
    )) {
      return;
    }

    final cells = DashboardWidgetLayoutUtils.layoutSlots(state.slots);
    final cell = cells.firstWhere((c) => c.slotIndex == event.slotIndex);
    await _applyResize(
      event.slotIndex,
      grow: event.grow,
      corner: cell.defaultResizeCorner(grow: event.grow),
      emit: emit,
    );
  }

  Future<void> _applyResize(
    int slotIndex, {
    required bool grow,
    required DashboardWidgetResizeCorner corner,
    required Emitter<DashboardWidgetsState> emit,
  }) async {
    final updatedSlots = DashboardWidgetResizeUtils.applyResize(
      slots: state.slots,
      slotIndex: slotIndex,
      grow: grow,
      corner: corner,
    );

    emit(
      state.copyWith(
        slots: updatedSlots,
        status: LoadingStatus.loaded,
        failure: null,
      ),
    );

    final result = await _dashboardRepository.syncDashboardWidgets(
      updatedSlots,
    );
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (success) =>
          emit(state.copyWith(status: LoadingStatus.loaded, failure: null)),
    );
  }

  Future<void> _onRemoveWidget(
    _RemoveWidget event,
    Emitter<DashboardWidgetsState> emit,
  ) async {
    final slotIndex = event.slotIndex;
    if (slotIndex < 0 || slotIndex >= state.slots.length) return;

    final slot = state.slots[slotIndex];
    if (slot.isEmpty) return;

    final updatedSlots = List<DashboardWidgetSlot>.from(state.slots);
    updatedSlots[slotIndex] = DashboardWidgetSlot(size: slot.size);

    emit(
      state.copyWith(
        slots: updatedSlots,
        targetSlotIndex: state.targetSlotIndex == slotIndex
            ? null
            : state.targetSlotIndex,
        status: LoadingStatus.loaded,
        failure: null,
      ),
    );

    final result = await _dashboardRepository.syncDashboardWidgets(
      updatedSlots,
    );
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (success) =>
          emit(state.copyWith(status: LoadingStatus.loaded, failure: null)),
    );
  }
}
