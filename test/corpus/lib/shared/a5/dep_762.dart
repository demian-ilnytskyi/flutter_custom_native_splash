import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Full-height dashboard widget panel (grid + customize entry).
class DashboardWidgetsSidebar extends StatelessWidget {
  const DashboardWidgetsSidebar({
    this.forceCustomizing = false,
    this.showActionRow = true,
    this.forceEmptySlots = false,
    this.withoutPadding = false,
    this.buttonIsCustomize,
    this.buttonPadding,
    super.key,
  });

  /// Forces the customize (edit) layout regardless of cubit state.
  final bool forceCustomizing;

  /// Hides the customize/done action row entirely.
  final bool showActionRow;

  /// Renders all slots as empty placeholders, ignoring bloc state.
  final bool forceEmptySlots;

  /// Renders panel background as transparent instead of [theme.surface].
  final bool withoutPadding;

  final bool? buttonIsCustomize;

  final EdgeInsetsGeometry? buttonPadding;

  void _exitCustomize(BuildContext context) {
    context.read<WidgetsSidebarCubit>().exitCustomize();
    context.read<DashboardWidgetsBloc>()
      ..add(const DashboardWidgetsEvent.clearTargetSlot())
      ..add(const DashboardWidgetsEvent.dragEnded())
      ..add(const DashboardWidgetsEvent.resizeDragEnded());
  }

  @override
  Widget build(BuildContext context) {
    final widgetsSidebarCubit = context.read<WidgetsSidebarCubit>();
    const outerPadding = DashboardConstants.widgetSidebarDefaultPadding;
    const bottomPadding = DashboardConstants.drawingToolsBarBottomOffset + 4;
    const gapAfterGrid = DashboardConstants.widgetGridGap * 2;

    return BlocSelector<WidgetsSidebarCubit, WidgetsSidebarState, (bool, bool)>(
      selector: (state) => (state.isCustomizing, state.isSelectionOpen),
      builder: (context, sidebarFlags) {
        final (cubitCustomizing, isSelectionOpen) = sidebarFlags;
        final isCustomizing = forceCustomizing || cubitCustomizing;
        return BlocBuilder<DashboardWidgetsBloc, DashboardWidgetsState>(
          buildWhen: (previous, current) =>
              previous.targetSlotIndex != current.targetSlotIndex ||
              previous.dragSourceSlotIndex != current.dragSourceSlotIndex ||
              previous.resizeSourceSlotIndex != current.resizeSourceSlotIndex,
          builder: (context, widgetsState) {
            final widgetsBloc = context.read<DashboardWidgetsBloc>();
            final blockScroll =
                widgetsState.dragSourceSlotIndex != null ||
                widgetsState.resizeSourceSlotIndex != null;

            return Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    physics: blockScroll
                        ? const NeverScrollableScrollPhysics()
                        : const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      if (!withoutPadding)
                        const SliverToBoxAdapter(
                          child: SizedBox(height: outerPadding),
                        ),
                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: withoutPadding ? 0 : outerPadding,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: DashboardWidgetsGrid(
                            isCustomizing: isCustomizing,
                            contentTapsEnabled:
                                !isCustomizing && !isSelectionOpen,
                            forceEmptySlots: forceEmptySlots,
                            onSlotTap: (slotIndex, _) {
                              widgetsBloc.add(
                                DashboardWidgetsEvent.slotTappedForSelection(
                                  slotIndex: slotIndex,
                                ),
                              );
                              widgetsSidebarCubit.openSelection();
                            },
                            onSlotRemove: (slotIndex) {
                              final wasTarget =
                                  widgetsState.targetSlotIndex == slotIndex;
                              widgetsBloc.add(
                                DashboardWidgetsEvent.removeWidget(
                                  slotIndex: slotIndex,
                                ),
                              );
                              if (wasTarget) {
                                widgetsSidebarCubit.dismissSelection();
                              }
                            },
                          ),
                        ),
                      ),
                      if (!withoutPadding)
                        const SliverToBoxAdapter(
                          child: SizedBox(height: outerPadding),
                        ),
                    ],
                  ),
                ),
                if (showActionRow)
                  Padding(
                    padding:
                        buttonPadding ??
                        const EdgeInsets.fromLTRB(
                          outerPadding,
                          gapAfterGrid,
                          outerPadding,
                          bottomPadding,
                        ),
                    child: DashboardWidgetsActionRow(
                      isCustomizing: buttonIsCustomize ?? isCustomizing,
                      onCustomize: widgetsSidebarCubit.enterCustomize,
                      onDone: () => _exitCustomize(context),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
