import 'package:flutter/material.dart';
import '../../shared/a5/dep_684.dart';

class DashboardLoadingView extends StatelessWidget {
  const DashboardLoadingView({this.horizontalOffset = 0, super.key});

  final double horizontalOffset;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    return Center(
      child: Transform.translate(
        offset: Offset(horizontalOffset, 0),
        child: SizedBox(
          height: 40,
          width: 40,
          child: CircularProgressIndicator(
            strokeWidth: 5,
            color: theme.panelGradientTop,
          ),
        ),
      ),
    );
  }
}
