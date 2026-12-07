import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class CanvasPreviewController {
  Future<bool?> Function({DateTime? calendarDayForStatus})? _persistCallback;

  /// When [notifyCalendar] is false, the canvas is still persisted, but
  /// [CanvasPreviewWidget.onPersistedEditedStatusChanged] is not called (avoids
  /// clearing the calendar pencil from server-backed state when the in-memory
  /// canvas is empty, e.g. on panel dispose / route switch without explicit close).
  bool _suppressPencilStatusCallback = false;

  /// Persists the preview canvas. See [_suppressPencilStatusCallback].
  Future<bool?> persistNow({
    bool notifyCalendar = true,
    DateTime? calendarDayForStatus,
  }) async {
    _suppressPencilStatusCallback = !notifyCalendar;
    final callback = _persistCallback;
    if (callback == null) {
      _suppressPencilStatusCallback = false;
      return null;
    }
    try {
      return await callback(
        calendarDayForStatus: calendarDayForStatus,
      );
    } finally {
      _suppressPencilStatusCallback = false;
    }
  }
}

/// Self-contained canvas preview. Provides its own blocs via DashboardBlocProvider.
/// Uses [StatefulWidget] to maintain BLoC instances and avoid recreation on rebuilds.
class CanvasPreviewWidget extends StatefulWidget {
  const CanvasPreviewWidget({
    this.calendarDay,
    this.controller,
    this.onPersistedEditedStatusChanged,
    super.key,
  });

  final DateTime? calendarDay;
  final CanvasPreviewController? controller;
  final void Function(DateTime day, {required bool isEdited})?
  onPersistedEditedStatusChanged;

  @override
  State<CanvasPreviewWidget> createState() => _CanvasPreviewWidgetState();
}

class _CanvasPreviewWidgetState extends State<CanvasPreviewWidget> {
  static const _previewSize = 100.0;
  SheetSelectorBloc? _sheetSelectorBloc;
  CanvasBloc? _canvasBloc;

  @override
  void initState() {
    super.initState();
    widget.controller?._persistCallback = _persistCurrentCanvasState;
  }

  @override
  void didUpdateWidget(covariant CanvasPreviewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._persistCallback = null;
      widget.controller?._persistCallback = _persistCurrentCanvasState;
    }
    if (oldWidget.calendarDay != widget.calendarDay &&
        oldWidget.calendarDay != null) {
      unawaited(_switchCalendarDay(previousDay: oldWidget.calendarDay!));
    }
  }

  Future<void> _switchCalendarDay({required DateTime previousDay}) async {
    final isEdited = await _persistCurrentCanvasState(
      calendarDayForStatus: previousDay,
      notifyCalendar: false,
    );
    if (isEdited ?? false) {
      widget.onPersistedEditedStatusChanged?.call(
        previousDay,
        isEdited: true,
      );
    }
    if (!mounted) return;

    final sheetBloc = _sheetSelectorBloc;
    if (sheetBloc == null || sheetBloc.isClosed) return;

    sheetBloc.add(
      SheetSelectorEvent.loadDashboard(
        defaultSheetName: context.l10n.sheetDefaultName,
        calendarDay: widget.calendarDay,
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DashboardBlocProvider(
      calendarDay: widget.calendarDay,
      child: Builder(
        builder: (context) {
          _sheetSelectorBloc = context.read<SheetSelectorBloc>();
          _canvasBloc = context.read<CanvasBloc>();

          return BlocListener<SheetSelectorBloc, SheetSelectorState>(
            // Fire when allCanvasItems changes while the selected sheet is
            // still the same. This covers the lazy-load path: the canvas
            // window fetch completes and items are merged into the state.
            listenWhen: (previous, current) {
              if (widget.calendarDay == null) return false;
              if (previous.selectedSheetId != current.selectedSheetId) return false;
              final sheetId = current.selectedSheetId;
              if (sheetId == null) return false;

              final prevItems = previous.allCanvasItems
                  .where((item) => item.sheetId == sheetId)
                  .toList();
              final currItems = current.allCanvasItems
                  .where((item) => item.sheetId == sheetId)
                  .toList();
              return prevItems.isEmpty && currItems.isNotEmpty;
            },
            listener: (context, sheetState) {
              final calendarDay = widget.calendarDay;
              if (calendarDay == null) return;
              final sheetId = sheetState.selectedSheetId;
              if (sheetId == null) return;

              // The DB sheet said isEdited=false but we now have real items.
              // Notify the calendar so the pencil indicator updates immediately.
              widget.onPersistedEditedStatusChanged?.call(
                calendarDay,
                isEdited: true,
              );
            },
            child: GestureDetector(
              onTap: () => _showCanvasModal(context),
              child: Container(
                width: _previewSize,
                height: _previewSize,
                decoration: BoxDecoration(
                  color: context.appThemeExt.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.appThemeExt.surfaceMid),
                  boxShadow: [
                    BoxShadow(
                      color: black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Reuse persisted sheet thumbnail (dashboard approach).
                    // Fallback to live canvas rendering when no thumbnail exists yet.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: _previewSize,
                        height: _previewSize,
                        child:
                            BlocSelector<
                              SheetSelectorBloc,
                              SheetSelectorState,
                              String?
                            >(
                              selector: (state) {
                                final selectedSheetId = state.selectedSheetId;
                                if (selectedSheetId == null) return null;
                                for (final sheet in state.sheets) {
                                  if (sheet.id == selectedSheetId) {
                                    return sheet.thumbnailUrl;
                                  }
                                }
                                return null;
                              },
                              builder: (context, thumbnailUrl) {
                                if (thumbnailUrl != null) {
                                  return ColoredBox(
                                    color: context.appThemeExt.surfaceMid,
                                    child: CachedNetworkImage(
                                      imageUrl: thumbnailUrl,
                                      fit: BoxFit.contain,
                                      errorWidget: (_, _, _) =>
                                          _buildLivePreviewFallback(),
                                    ),
                                  );
                                }
                                return _buildLivePreviewFallback();
                              },
                            ),
                      ),
                    ),
                    // Expand button in bottom right
                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: context.appThemeExt.surfaceCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: context.appThemeExt.inputBorder,
                          ),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            ImageConstant.iconPreview,
                            width: 14,
                            height: 14,
                            colorFilter: ColorFilter.mode(
                              context.appThemeExt.textPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLivePreviewFallback() => const IgnorePointer(
    child: CanvasPreviewContent(scale: 0.1, previewSize: _previewSize),
  );

  Future<void> _showCanvasModal(BuildContext context) async {
    final screenSize = MediaQuery.sizeOf(context);
    final modalPadding = screenSize.width * 0.025;
    final availableWidth = screenSize.width - (modalPadding * 2);
    final availableHeight = screenSize.height - (modalPadding * 2);

    final sheetSelectorBloc = context.read<SheetSelectorBloc>();
    final sheetFoldersBloc = context.read<SheetFoldersBloc>();
    final sheetActionDialogCubit = context.read<SheetActionDialogCubit>();
    final canvasBloc = context.read<CanvasBloc>();
    final dashboardModeBloc = context.read<DashboardModeBloc>();
    final drawingToolsBloc = context.read<DrawingToolsBloc>();
    final penOptionsBloc = context.read<PenOptionsBloc>();
    final shapeOptionsBloc = context.read<ShapeOptionsBloc>();
    final canvasEditOptionsBloc = context.read<CanvasEditOptionsBloc>();
    final canvasItemPaletteCubit = context.read<CanvasItemPaletteCubit>();
    final stickerOptionsBloc = context.read<StickerOptionsBloc>();
    final widgetsSidebarCubit = context.read<WidgetsSidebarCubit>();
    final dashboardWidgetsBloc = context.read<DashboardWidgetsBloc>();
    final dashboardCalendarDataBloc = context.read<DashboardCalendarDataBloc>();
    final dashboardTasksDataBloc = context.read<DashboardTasksDataBloc>();
    final dashboardNotesDataBloc = context.read<DashboardNotesDataBloc>();
    final dashboardWeatherDataBloc = context.read<DashboardWeatherDataBloc>();

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.canvasPreviewLabel,
      barrierColor: black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (modalContext, animation, secondaryAnimation) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: sheetSelectorBloc),
            BlocProvider.value(value: sheetFoldersBloc),
            BlocProvider.value(value: sheetActionDialogCubit),
            BlocProvider.value(value: canvasBloc),
            BlocProvider.value(value: dashboardModeBloc),
            BlocProvider.value(value: drawingToolsBloc),
            BlocProvider.value(value: penOptionsBloc),
            BlocProvider.value(value: shapeOptionsBloc),
            BlocProvider.value(value: canvasEditOptionsBloc),
            BlocProvider.value(value: canvasItemPaletteCubit),
            BlocProvider.value(value: stickerOptionsBloc),
            BlocProvider.value(value: widgetsSidebarCubit),
            BlocProvider.value(value: dashboardWidgetsBloc),
            BlocProvider.value(value: dashboardCalendarDataBloc),
            BlocProvider.value(value: dashboardTasksDataBloc),
            BlocProvider.value(value: dashboardNotesDataBloc),
            BlocProvider.value(value: dashboardWeatherDataBloc),
          ],
          child: Center(
            child: Material(
              color: context.appThemeExt.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: context.appThemeExt.surfaceMid),
              ),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: availableWidth,
                height: availableHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: BlocSelector<CanvasBloc, CanvasState, double>(
                        selector: (state) => state.scale,
                        builder: (context, scale) =>
                            DashboardDottedBackground(scale: scale),
                      ),
                    ),
                    const DashboardBody(
                      showSelectedSheetHeader: false,
                      showWidgetsSidebar: false,
                    ),
                    // Full screen close/expand button in bottom right
                    Positioned(
                      bottom: 24,
                      right: 16,
                      child: GestureDetector(
                        onTap: () => Navigator.of(modalContext).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.appThemeExt.surfaceCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: context.appThemeExt.surfaceMid,
                            ),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              ImageConstant.iconPreview,
                              width: 20,
                              height: 20,
                              colorFilter: ColorFilter.mode(
                                context.appThemeExt.textPrimary,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    await _persistCurrentCanvasState(
      sheetSelectorBloc: sheetSelectorBloc,
      canvasBloc: canvasBloc,
    );
  }

  Future<bool?> _persistCurrentCanvasState({
    SheetSelectorBloc? sheetSelectorBloc,
    CanvasBloc? canvasBloc,
    DateTime? calendarDayForStatus,
    bool notifyCalendar = true,
  }) async {
    final effectiveSheetSelectorBloc = sheetSelectorBloc ?? _sheetSelectorBloc;
    final effectiveCanvasBloc = canvasBloc ?? _canvasBloc;
    if (effectiveSheetSelectorBloc == null || effectiveCanvasBloc == null) {
      return null;
    }
    if (effectiveSheetSelectorBloc.isClosed || effectiveCanvasBloc.isClosed) {
      return null;
    }
    final selectedSheetId = effectiveSheetSelectorBloc.state.selectedSheetId;
    if (selectedSheetId == null) return null;

    final canvasState = effectiveCanvasBloc.state;
    final items = DashboardCanvasDataUtils.getSyncableCanvasItems(
      itemPositions: canvasState.itemPositions,
      itemRotations: canvasState.itemRotations,
      textItems: canvasState.textItems,
      drawingStrokes: canvasState.drawingStrokes,
      drawingShapes: canvasState.drawingShapes,
      drawingStickers: canvasState.drawingStickers,
      sheetId: selectedSheetId,
    );
    final currentItemsForSheet = effectiveSheetSelectorBloc.state.allCanvasItems
        .where((item) => item.sheetId == selectedSheetId)
        .toList();
    if (!listEquals(currentItemsForSheet, items)) {
      effectiveSheetSelectorBloc.add(SheetSelectorEvent.updateItems(items));
      await effectiveSheetSelectorBloc.stream.firstWhere((state) {
        final currentItems = state.allCanvasItems
            .where((item) => item.sheetId == selectedSheetId)
            .toList();
        return listEquals(currentItems, items);
      }).timeout(const Duration(seconds: 2), onTimeout: () => effectiveSheetSelectorBloc.state);
    }
    await effectiveSheetSelectorBloc.flushPendingSyncNow();
    final isEdited = items.isNotEmpty;
    final controller = widget.controller;
    final skipCalendarPencilStatus =
        !notifyCalendar ||
        (controller != null && controller._suppressPencilStatusCallback);
    final dayForStatus = calendarDayForStatus ?? widget.calendarDay;
    if (!skipCalendarPencilStatus && dayForStatus != null) {
      widget.onPersistedEditedStatusChanged?.call(
        dayForStatus,
        isEdited: isEdited,
      );
    }
    return isEdited;
  }
}
