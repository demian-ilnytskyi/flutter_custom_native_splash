import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_177.dart';
import 'dep_198.dart';

class NotificationAdminButton extends StatelessWidget {
  const NotificationAdminButton({
    super.key,
    required this.apps,
  });

  final List<AdminAppModel> apps;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: () {
          Navigator.of(context).push(
            NotificationAdminPage.route(apps: apps),
          );
        },
        icon: Icon(
          Icons.admin_panel_settings_outlined,
          color: AppColors.primary,
          size: 18.sp,
        ),
        label: Text(
          'India papa whiskey '.tr(),
          style: AppTextStyles.bodySMedium.copyWith(
            color: AppColors.primary,
          ),
        ),
      );
}
