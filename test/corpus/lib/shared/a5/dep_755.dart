import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_745.dart';
import 'dep_673.dart';
import 'dep_746.dart';
import 'dep_675.dart';
import 'dep_676.dart';
import 'dep_754.dart';
import 'dep_756.dart';
import 'dep_757.dart';
import 'dep_758.dart';
import 'dep_759.dart';
import 'dep_760.dart';
import 'dep_761.dart';
import 'dep_762.dart';

class DashboardBody extends StatelessWidget {
  const DashboardBody({
    this.showSelectedSheetHeader = true,
    this.showWidgetsSidebar = true,
    super.key,
  });
  static const double _navigationBarWidth = 88;
  final bool showSelectedSheetHeader;
  final bool showWidgetsSidebar;

  static void handleCreateSheet(
    BuildContext context,
    List<DrawingSheet> sheets, {
    String? folderId,
  }) =>
      DashboardSheetUtils.handleCreateSheet(
        context,
        sheets,
        folderId: folderId,
      );

  static void handleCreateFolder(BuildContext context) =>
      DashboardSheetUtils.handleCreateFolder(context);

  static void handleSheetLongPress(
    BuildContext context,
    DrawingSheet sheet,
    List<DrawingSheet> sheets,
  ) =>
      DashboardSheetUtils.handleSheetLongPress(context, sheet, sheets);

  static void handleFolderMenuTap(BuildContext context, SheetFolder folder) =>
      DashboardSheetUtils.handleFolderMenuTap(context, folder);

  @override
  Widget build(BuildContext context) {
    return BlocListener<DrawingToolsBloc, DrawingToolsState>(
      listenWhen: (previous, current) =>
          previous.selectedTool != current.selectedTool,
      listener: (context, state) {
        final isEditingText =
            context.read<CanvasBloc>().state.editingTextItemId != null;
        if (!state.selectedTool.isText && !isEditingText) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: BlocBuilder<SheetSelectorBloc, SheetSelectorState>(
        buildWhen: (previous, current) =>
            previous.isLoadingDashboard != current.isLoadingDashboard ||
            previous.sheets != current.sheets ||
            previous.selectedSheetId != current.selectedSheetId ||
            previous.isOverlayVisible != current.isOverlayVisible,
        builder: (context, state) {
          final sheets = state.sheets;
          final selectedSheetId = state.selectedSheetId;
          final isOverlayVisible = state.isOverlayVisible;

          if (state.isLoadingDashboard) {
            return const DashboardLoadingView(
              horizontalOffset: -DashboardBody._navigationBarWidth / 2,
            );
          }

          if (sheets.isEmpty) return const SizedBox.shrink();

          final selectedSheetName = sheets
              .firstWhere(
                (s) => s.id == selectedSheetId,
                orElse: () => sheets.first,
              )
              .name;

          return SafeArea(
            bottom: false,
            child: DashboardWidgetLayoutKeysScope(
              child: _DashboardMainLayout(
                showSelectedSheetHeader: showSelectedSheetHeader,
                showWidgetsSidebar: showWidgetsSidebar,
                isOverlayVisible: isOverlayVisible,
                selectedSheetName: selectedSheetName,
              ),
            ),
          );
        },
      ),
    );
  }

  static void _duplicateSelectedCanvasItems(BuildContext context) {
    final canvasState = context.read<CanvasBloc>().state;
    final selectedIds = canvasState.selectedItemIds;
    if (selectedIds.isEmpty) return;

    context.read<CanvasEditOptionsBloc>().add(
          CanvasEditOptionsEvent.duplicateSelectedItemsRequested(
            selectedItemIds: selectedIds,
            textItems: canvasState.textItems,
            strokes: canvasState.drawingStrokes,
            shapes: canvasState.drawingShapes,
            stickers: canvasState.drawingStickers,
            itemPositions: canvasState.itemPositions,
            itemRotations: canvasState.itemRotations,
          ),
        );
  }

  static void _deleteSelectedCanvasItems(BuildContext context) {
    final canvasState = context.read<CanvasBloc>().state;
    final selectedIds = canvasState.selectedItemIds;
    if (selectedIds.isEmpty) return;

    context.read<CanvasEditOptionsBloc>().add(
          CanvasEditOptionsEvent.deleteSelectedItemsRequested(
            selectedItemIds: selectedIds,
            textItems: canvasState.textItems,
            strokes: canvasState.drawingStrokes,
            shapes: canvasState.drawingShapes,
            stickers: canvasState.drawingStickers,
            itemPositions: canvasState.itemPositions,
          ),
        );
  }
}

class _DashboardMainLayout extends StatelessWidget {
  const _DashboardMainLayout({
    required this.showSelectedSheetHeader,
    required this.showWidgetsSidebar,
    required this.isOverlayVisible,
    required this.selectedSheetName,
  });

  final bool showSelectedSheetHeader;
  final bool showWidgetsSidebar;
  final bool isOverlayVisible;
  final String selectedSheetName;

  @override
  Widget build(BuildContext context) {
    Widget buildLayout({required bool isWidgetsSidebarOpen}) {
      final widgetsSidebarWidth =
          DashboardWidgetLayoutUtils.resolveWidgetsSidebarWidth(context);
      const duration = DashboardConstants.widgetSidebarAnimationDuration;
      const curve = DashboardConstants.widgetSidebarAnimationCurve;

      return Stack(
        fit: StackFit.expand,
        children: [
          AnimatedPadding(
            duration: duration,
            curve: curve,
            padding: EdgeInsets.only(
              right: showWidgetsSidebar && isWidgetsSidebarOpen
                  ? widgetsSidebarWidth
                  : 0,
            ),
            child: Stack(
              children: [
                const DashboardCanvas(),
                DashboardHud(
                  showSelectedSheetHeader: showSelectedSheetHeader,
                  showWidgetsSidebar: showWidgetsSidebar,
                  isOverlayVisible: isOverlayVisible,
                  selectedSheetName: selectedSheetName,
                  onDuplicateSelected: () =>
                      DashboardBody._duplicateSelectedCanvasItems(context),
                  onDeleteSelected: () =>
                      DashboardBody._deleteSelectedCanvasItems(context),
                ),
              ],
            ),
          ),
          if (showWidgetsSidebar) ...[
            DashboardSlideSidebarSlot(
              isOpen: isWidgetsSidebarOpen,
              width: widgetsSidebarWidth,
              child: const DashboardWidgetsSidebar(),
            ),
            Positioned.fill(
              key: DashboardWidgetLayoutKeys.of(context).layerKey,
              child: const IgnorePointer(child: DashboardWidgetDragGhost()),
            ),
          ],
        ],
      );
    }

    if (!showWidgetsSidebar) {
      return buildLayout(isWidgetsSidebarOpen: false);
    }

    return BlocSelector<WidgetsSidebarCubit, WidgetsSidebarState, bool>(
      selector: (state) => state.isPanelVisible,
      builder: (context, isWidgetsSidebarOpen) =>
          buildLayout(isWidgetsSidebarOpen: isWidgetsSidebarOpen),
    );
  }
}
