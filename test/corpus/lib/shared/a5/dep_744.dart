import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_638.dart';
import 'dep_745.dart';
import 'dep_673.dart';
import 'dep_746.dart';
import 'dep_674.dart';
import 'dep_747.dart';
import 'dep_675.dart';
import 'dep_741.dart';
import 'dep_676.dart';
import 'dep_682.dart';
import 'dep_683.dart';
import 'dep_748.dart';
import 'dep_749.dart';
import 'dep_750.dart';
import 'dep_751.dart';
import 'dep_752.dart';
import 'dep_753.dart';
import 'dep_754.dart';

class DashboardBlocProvider extends StatelessWidget {
  const DashboardBlocProvider({
    required this.child,
    this.calendarDay,
    this.startWithWidgetsSidebarClosed = false,
    super.key,
  });
  final Widget child;
  final DateTime? calendarDay;
  final bool startWithWidgetsSidebarClosed;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => GetIt.I.get<SheetFoldersBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<SheetSelectorBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<SheetActionDialogCubit>()),
          BlocProvider(create: (_) => GetIt.I.get<DashboardModeBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<DrawingToolsBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<CanvasBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<CanvasEditOptionsBloc>()),
          BlocProvider(
            key: ValueKey(
              'startWithWidgetsSidebarClosed_$startWithWidgetsSidebarClosed',
            ),
            create: (_) {
              final cubit = GetIt.I.get<WidgetsSidebarCubit>();
              if (startWithWidgetsSidebarClosed && cubit.state.isPanelVisible) {
                cubit.togglePanel();
              }
              return cubit;
            },
          ),
          BlocProvider(create: (_) => GetIt.I.get<DashboardWidgetsBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<DashboardCalendarDataBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<DashboardTasksDataBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<DashboardNotesDataBloc>()),
          BlocProvider(create: (_) => GetIt.I.get<DashboardWeatherDataBloc>()),
        ],
        child: _InitializeSheets(calendarDay: calendarDay, child: child),
      );
}

class _InitializeSheets extends StatefulWidget {
  const _InitializeSheets({required this.child, this.calendarDay});
  final Widget child;
  final DateTime? calendarDay;

  @override
  State<_InitializeSheets> createState() => _InitializeSheetsState();
}

class _InitializeSheetsState extends State<_InitializeSheets> {
  void _syncCanvasItems(CanvasState state) {
    final sheetBloc = context.read<SheetSelectorBloc>();
    final sheetId = sheetBloc.state.selectedSheetId;
    if (sheetId == null) return;

    final items = DashboardCanvasDataUtils.getSyncableCanvasItems(
      itemPositions: state.itemPositions,
      itemRotations: state.itemRotations,
      textItems: state.textItems,
      drawingStrokes: state.drawingStrokes,
      drawingShapes: state.drawingShapes,
      drawingStickers: state.drawingStickers,
      sheetId: sheetId,
    );

    final currentSheetItems = sheetBloc.state.allCanvasItems
        .where((item) => item.sheetId == sheetId)
        .toList();
    if (listEquals(currentSheetItems, items)) {
      return;
    }

    sheetBloc.add(SheetSelectorEvent.updateItems(items));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sheetBloc = context.read<SheetSelectorBloc>();
    if (sheetBloc.state.sheets.isEmpty) {
      sheetBloc.add(
        SheetSelectorEvent.loadDashboard(
          defaultSheetName: context.l10n.sheetDefaultName,
          calendarDay: widget.calendarDay,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
        listeners: [
          BlocListener<SheetSelectorBloc, SheetSelectorState>(
            listenWhen: (previous, current) =>
                !listEquals(previous.folders, current.folders),
            listener: (context, state) {
              context.read<SheetFoldersBloc>().add(
                    SheetFoldersEvent.applyLoadedFolders(state.folders),
                  );
            },
          ),
          BlocListener<SheetSelectorBloc, SheetSelectorState>(
            listenWhen: (previous, current) =>
                previous.selectedSheetId != current.selectedSheetId ||
                (previous.sheets.isEmpty && current.sheets.isNotEmpty) ||
                !listEquals(previous.palettes, current.palettes) ||
                previous.activePaletteId != current.activePaletteId,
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

              final itemsForSheet = state.allCanvasItems
                  .where((item) => item.sheetId == state.selectedSheetId)
                  .toList();

              if (itemsForSheet.isEmpty && state.selectedSheetId != null) {
                context.read<CanvasBloc>().add(
                      const CanvasEvent.initializeItems([]),
                    );
              } else {
                context.read<CanvasBloc>().add(
                      CanvasEvent.initializeItems(itemsForSheet),
                    );
              }

              final visibleCanvasRect =
                  context.read<CanvasBloc>().state.visibleCanvasRect;
              if (state.selectedSheetId != null && visibleCanvasRect != null) {
                context.read<SheetSelectorBloc>().add(
                      SheetSelectorEvent.requestVisibleWindow(
                        sheetId: state.selectedSheetId!,
                        visibleRect:
                            DashboardPositionUtils.canvasRectToCenterRelative(
                          visibleCanvasRect,
                        ),
                      ),
                    );
              }
            },
          ),
          BlocListener<SheetSelectorBloc, SheetSelectorState>(
            listenWhen: (previous, current) =>
                previous.selectedSheetId == current.selectedSheetId &&
                !listEquals(previous.allCanvasItems, current.allCanvasItems),
            listener: (context, state) {
              final itemsForSheet = state.allCanvasItems
                  .where((item) => item.sheetId == state.selectedSheetId)
                  .toList();

              context.read<CanvasBloc>().add(
                    CanvasEvent.initializeItems(itemsForSheet,
                        resetHistory: false),
                  );
            },
          ),
          BlocListener<CanvasBloc, CanvasState>(
            listenWhen: (previous, current) =>
                previous.visibleCanvasRect != current.visibleCanvasRect,
            listener: (context, canvasState) {
              if (canvasState.isCanvasInteractionLocked) return;
              final sheetId =
                  context.read<SheetSelectorBloc>().state.selectedSheetId;
              final visibleCanvasRect = canvasState.visibleCanvasRect;
              if (sheetId == null || visibleCanvasRect == null) return;
              context.read<SheetSelectorBloc>().add(
                    SheetSelectorEvent.requestVisibleWindow(
                      sheetId: sheetId,
                      visibleRect:
                          DashboardPositionUtils.canvasRectToCenterRelative(
                        visibleCanvasRect,
                      ),
                    ),
                  );
            },
          ),
          BlocListener<PenOptionsBloc, PenOptionsState>(
            listenWhen: (previous, current) =>
                !listEquals(previous.palettes, current.palettes) ||
                previous.activePaletteId != current.activePaletteId ||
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
          BlocListener<CanvasBloc, CanvasState>(
            listenWhen: (previous, current) =>
                (previous.isDragging && !current.isDragging) ||
                (previous.activeStroke != null &&
                    current.activeStroke == null) ||
                (previous.activeShape != null && current.activeShape == null) ||
                (previous.activeSticker != null &&
                    current.activeSticker == null) ||
                (!current.isDragging &&
                    !mapEquals(
                        previous.itemRotations, current.itemRotations)) ||
                (!current.isDragging &&
                    !listEquals(previous.textItems, current.textItems)) ||
                (!current.isDragging &&
                    !listEquals(
                        previous.drawingStrokes, current.drawingStrokes)) ||
                (!current.isDragging &&
                    !listEquals(
                        previous.drawingShapes, current.drawingShapes)) ||
                (!current.isDragging &&
                    !listEquals(
                        previous.drawingStickers, current.drawingStickers)),
            listener: (context, state) => _syncCanvasItems(state),
          ),
          BlocListener<CanvasBloc, CanvasState>(
            listenWhen: (previous, current) =>
                previous.drawingStickers.length <
                current.drawingStickers.length,
            listener: (context, _) {
              final stickerBloc = context.read<StickerOptionsBloc>();
              final queued = stickerBloc.state.stickerQueuedForPlacement;
              if (queued != null) {
                stickerBloc.add(StickerOptionsEvent.recordStickerUsed(queued));
              }
              stickerBloc.add(
                const StickerOptionsEvent.clearStickerQueuedForPlacement(),
              );
            },
          ),
          BlocListener<DrawingToolsBloc, DrawingToolsState>(
            listenWhen: (previous, current) =>
                previous.selectedTool == DrawingTool.stickers &&
                current.selectedTool != DrawingTool.stickers,
            listener: (context, _) {
              context.read<StickerOptionsBloc>().add(
                    const StickerOptionsEvent.clearStickerQueuedForPlacement(),
                  );
            },
          ),
          BlocListener<StickerOptionsBloc, StickerOptionsState>(
            listenWhen: (previous, current) =>
                previous.customStickerDeleteSyncToken !=
                current.customStickerDeleteSyncToken,
            listener: (context, state) {
              final storagePath = state.customStickerDeleteStoragePath;
              if (storagePath == null || storagePath.isEmpty) return;
              context.read<SheetSelectorBloc>().add(
                    SheetSelectorEvent.afterCustomStickerDeleted(
                      storagePath: storagePath,
                      affectedSheetIds:
                          state.customStickerDeleteAffectedSheetIds,
                    ),
                  );
            },
          ),
        ],
        child: widget.child,
      );
}
