import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Common dashboard widget slot shell for both empty and filled variants.
class DashboardWidgetSlotView extends StatelessWidget {
  const DashboardWidgetSlotView({
    this.size = DashboardWidgetSize.small,
    this.isFilled = false,
    this.showLabel = true,
    this.showBorder = false,
    this.child,
    super.key,
  });

  final DashboardWidgetSize size;
  final bool isFilled;
  final bool showLabel;
  final bool showBorder;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final theme = context.appThemeExt;

    return SizedBox(
      width: DashboardWidgetLayoutUtils.resolveWidgetSlotWidth(size),
      height: DashboardWidgetLayoutUtils.resolveWidgetSlotHeight(size),
      child: SurfaceCardWidget(
        color: isFilled
            ? theme.surfaceCard
            : theme.inputBorder.withValues(alpha: 0.5),
        borderRadius: DashboardConstants.widgetSlotBorderRadius,
        border: showBorder
            ? Border.all(color: theme.inputBorder)
            : Border.all(color: theme.mainDark),
        child:
            child ??
            (showLabel
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        l10n.dashboardWidgetAddEmpty,
                        style: textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : const SizedBox.shrink()),
      ),
    );
  }
}
