import 'package:flutter/material.dart';
import '../../shared/a5/dep_799.dart';
import '../../shared/a5/dep_802.dart';
import '../../shared/a5/dep_684.dart';

class InAppNotificationView extends StatelessWidget {
  const InAppNotificationView({required this.initRoute, super.key});
  final String? initRoute;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appThemeExt;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: appTheme.surfaceCard,
      surfaceTintColor: Colors.transparent,
      alignment: Alignment.bottomRight,
      contentPadding: EdgeInsets.zero,
      clipBehavior: Clip.none,
      elevation: 12,
      shadowColor: appTheme.mainDark.withValues(alpha: 0.15),
      content: InAppNotificationBlocProvider(
        child: InAppNotificationBody(initRoute: initRoute),
      ),
    );
  }
}
