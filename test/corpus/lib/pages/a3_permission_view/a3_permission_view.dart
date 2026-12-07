import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a3/dep_495.dart';
import '../../shared/a3/dep_496.dart';
import '../../shared/a3/dep_434.dart';

class PermissionView extends StatelessWidget {
  const PermissionView({
    required this.failure,
    required this.appName,
    super.key,
  });
  final SomeFailure failure;
  final String appName;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.r),
      ),
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      surfaceTintColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      clipBehavior: Clip.none,
      content: PermissionBlocProvider(
        child: PermissionBody(
          failure: failure,
          appName: appName,
        ),
      ),
    );
  }
}
