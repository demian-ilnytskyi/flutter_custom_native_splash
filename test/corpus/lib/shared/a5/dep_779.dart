import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Circled minus control for removing a widget from a filled dashboard slot.
class DashboardWidgetSlotRemoveButton extends StatelessWidget {
  const DashboardWidgetSlotRemoveButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;

    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.mainText2,
          shape: BoxShape.circle,
          border: Border.all(color: theme.mainDark, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: SvgImageWidget(
            ImageConstant.iconMinus,
            size: 18,
            color: theme.surface,
          ),
        ),
      ),
    );
  }
}
