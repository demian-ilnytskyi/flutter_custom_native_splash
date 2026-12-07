import 'package:flutter/material.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_745.dart';
import '../../shared/a5/dep_776.dart';
import '../../shared/a5/dep_684.dart';

/// One [DashboardWidgetSize.all] category block with title and S/M/L slots.
class WidgetSelectionCategoryPreview extends StatelessWidget {
  const WidgetSelectionCategoryPreview({
    required this.title,
    this.categoryType,
    this.onSlotTap,
    super.key,
  });

  final String title;
  final DashboardWidgetType? categoryType;
  final DashboardWidgetSelectionTap? onSlotTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final theme = context.appThemeExt;
    const gap = DashboardConstants.widgetGridGap;
    const innerPadding = DashboardConstants.widgetSelectionCategoryInnerPadding;
    const titleHeight = 36.0;
    final categoryWidth =
        DashboardWidgetLayoutUtils.resolveWidgetSelectionCategoryWidth();
    final slotsLayoutHeight =
        DashboardWidgetLayoutUtils.resolveWidgetSlotHeight(
      DashboardWidgetSize.large,
    );
    final categoryHeight =
        innerPadding * 2 + titleHeight + gap + slotsLayoutHeight;

    return SizedBox(
      width: categoryWidth,
      height: categoryHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.surfaceMid,
          borderRadius: BorderRadius.circular(
            DashboardConstants.widgetSlotBorderRadius,
          ),
          border: Border.all(color: theme.inputBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(innerPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: titleHeight,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: textTheme.titleLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: gap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Row(
                        children: [
                          _buildSelectionSlotTile(
                            size: DashboardWidgetSize.small,
                          ),
                          const SizedBox(width: gap),
                          _buildSelectionSlotTile(
                            size: DashboardWidgetSize.small,
                            smallCalendarVariant:
                                DashboardCalendarSmallVariant.month,
                          ),
                        ],
                      ),
                      const SizedBox(height: gap),
                      _buildSelectionSlotTile(size: DashboardWidgetSize.medium),
                    ],
                  ),
                  const SizedBox(width: gap),
                  _buildSelectionSlotTile(size: DashboardWidgetSize.large),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionSlotTile({
    required DashboardWidgetSize size,
    DashboardCalendarSmallVariant smallCalendarVariant =
        DashboardCalendarSmallVariant.events,
  }) {
    final fillType = categoryType.previewFillTypeForSelectionSlot(
      size: size,
      smallCalendarVariant: smallCalendarVariant,
    );

    if (fillType == null) {
      return DashboardWidgetSlotTile.empty(
        size: size,
        showBorder: true,
        showEmptyLabel: false,
      );
    }

    return DashboardWidgetSlotTile.preview(
      size: size,
      type: fillType,
      smallCalendarVariant: smallCalendarVariant,
      showBorder: true,
      onTap: onSlotTap == null || categoryType == null
          ? null
          : () => onSlotTap!(
                type: categoryType!,
                previewSize: size,
                previewCalendarVariant: smallCalendarVariant,
              ),
    );
  }
}
