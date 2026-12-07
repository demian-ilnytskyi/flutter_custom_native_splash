import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Left panel for picking a widget type (opened from an empty grid cell).
class WidgetSelectionSidebar extends StatelessWidget {
  const WidgetSelectionSidebar({super.key});

  void _dismissSelection(BuildContext context) {
    context.read<DashboardWidgetsBloc>().add(
          const DashboardWidgetsEvent.clearTargetSlot(),
        );
    context.read<WidgetsSidebarCubit>().dismissSelection();
  }

  DashboardWidgetSelectionTap _widgetSelectionTap(BuildContext context) {
    return ({
      required DashboardWidgetType type,
      required DashboardWidgetSize previewSize,
      DashboardCalendarSmallVariant previewCalendarVariant =
          DashboardCalendarSmallVariant.events,
    }) {
      context.read<DashboardWidgetsBloc>().add(
            DashboardWidgetsEvent.selectWidget(
              type: type,
              previewCalendarVariant: previewCalendarVariant,
            ),
          );
      context.read<WidgetsSidebarCubit>().dismissSelection();
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final theme = context.appThemeExt;
    const categoryGap = DashboardConstants.widgetGridGap * 2;
    const horizontal = DashboardConstants.widgetSidebarDefaultPadding;
    final contentWidth =
        DashboardWidgetLayoutUtils.resolveWidgetSelectionCategoryWidth();
    final panelWidth =
        DashboardWidgetLayoutUtils.resolveWidgetSelectionSidebarWidth(context);
    const categories = DashboardConstants.widgetSelectionCategoryTypes;

    return SizedBox(
      width: panelWidth,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.surfaceCard,
          border: Border(right: BorderSide(color: theme.borderLight)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: horizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: DashboardConstants.widgetSidebarDefaultPadding * 2,
              ),
              SizedBox(
                width: contentWidth,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.dashboardWidgetSelectTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AppCloseButton(onTap: () => _dismissSelection(context)),
                  ],
                ),
              ),
              const SizedBox(
                height: DashboardConstants.widgetSidebarDefaultPadding,
              ),
              Expanded(
                child: SizedBox(
                  width: contentWidth,
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: categories.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: categoryGap),
                    itemBuilder: (_, index) => WidgetSelectionCategoryPreview(
                      title: categories[index].widgetSelectionTitle(context),
                      categoryType: categories[index],
                      onSlotTap: _widgetSelectionTap(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: DashboardConstants.widgetSidebarDefaultPadding,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
