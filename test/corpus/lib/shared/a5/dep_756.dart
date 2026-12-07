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
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class DashboardHud extends StatelessWidget {
  const DashboardHud({
    required this.showSelectedSheetHeader,
    required this.showWidgetsSidebar,
    required this.isOverlayVisible,
    required this.selectedSheetName,
    required this.onDuplicateSelected,
    required this.onDeleteSelected,
    super.key,
  });

  final bool showSelectedSheetHeader;
  final bool showWidgetsSidebar;
  final bool isOverlayVisible;
  final String selectedSheetName;
  final VoidCallback onDuplicateSelected;
  final VoidCallback onDeleteSelected;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DashboardModeBloc, DashboardModeState, DashboardMode>(
      selector: (state) => state.selectedMode,
      builder: (context, mode) {
        return BlocSelector<
          DrawingToolsBloc,
          DrawingToolsState,
          (bool, bool, bool)
        >(
          selector: (state) => (
            state.selectedTool.isPencil,
            state.selectedTool.isShapes,
            state.selectedTool.isStickers,
          ),
          builder: (context, toolsData) {
            final (isPencilSelected, isShapesSelected, isStickersSelected) =
                toolsData;
            final isSingleSelect = mode.isSingleSelectMode;
            final isPenOptionsVisible = isSingleSelect && isPencilSelected;
            final isShapeOptionsVisible = isSingleSelect && isShapesSelected;
            final isStickerOptionsVisible =
                isSingleSelect && isStickersSelected;
            final isOptionsVisible =
                isPenOptionsVisible ||
                isShapeOptionsVisible ||
                isStickerOptionsVisible;
            final isPortrait =
                MediaQuery.orientationOf(context) == Orientation.portrait;

            return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
              selector: (state) => state.appVersionEnum,
              builder: (context, appVersion) {
                final optionsLeft = DashboardPositionUtils.optionsBarLeftInset(
                  appVersion: appVersion,
                  isPortrait: isPortrait,
                );

                return Stack(
                  children: [
                    if (showSelectedSheetHeader && !isOverlayVisible)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            16,
                            showWidgetsSidebar ? 72 : 16,
                            16,
                          ),
                          child: Row(
                            children: [
                              Flexible(
                                child: DashboardSelectedSheet(
                                  selectedSheetName: selectedSheetName,
                                  onTap: () =>
                                      context.read<SheetSelectorBloc>().add(
                                        const SheetSelectorEvent.toggleOverlay(),
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    if (showWidgetsSidebar)
                      Positioned(
                        top: 16,
                        right: 16,
                        child:
                            BlocSelector<
                              WidgetsSidebarCubit,
                              WidgetsSidebarState,
                              bool
                            >(
                              selector: (state) => state.isPanelVisible,
                              builder: (context, isSidebarExpanded) {
                                final widgetsSidebarCubit = context
                                    .read<WidgetsSidebarCubit>();
                                return WidgetsSidebarToggleButton(
                                  isExpanded: isSidebarExpanded,
                                  onTap: widgetsSidebarCubit.togglePanel,
                                );
                              },
                            ),
                      ),

                    DrawingToolOptionsAnimatedLayer(
                      isVisible: isOptionsVisible,
                      isPencilVisible: isPenOptionsVisible,
                      isShapesVisible: isShapeOptionsVisible,
                      isStickersVisible: isStickerOptionsVisible,
                      toolbarHeight:
                          DashboardConstants.drawingToolsBarBottomOffset +
                          DashboardConstants.drawingToolbarBarHeight,
                      left: optionsLeft,
                      right: 16,
                    ),

                    Positioned(
                      bottom: 24,
                      left: 16,
                      right: 16,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const DashboardModeButtons(),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BlocSelector<CanvasBloc, CanvasState, int>(
                              selector: (state) => state.selectedItemIds.length,
                              builder: (context, selectedCount) {
                                final isCommonOptionsVisible =
                                    mode.isMultiSelectMode && selectedCount > 1;
                                return DrawingToolbarPanelSwitcher(
                                  panelKey: isSingleSelect
                                      ? 'Quartz alpha '
                                      : isCommonOptionsVisible
                                      ? 'Lima sierra zu'
                                      : 'Quar',
                                  child: isSingleSelect
                                      ? const DrawingToolsBar()
                                      : isCommonOptionsVisible
                                      ? CommonOptionsTopBar(
                                          onDuplicate: onDuplicateSelected,
                                          onDelete: onDeleteSelected,
                                        )
                                      : const SizedBox.shrink(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
