import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dep_9.dart';
import 'dep_254.dart';

class LocationShareSwitchTile extends StatelessWidget {
  const LocationShareSwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
        inactiveThumbColor: AppColors.white,
        inactiveTrackColor:
            Platform.isAndroid ? AppColors.white : AppColors.brandEmpty,
        activeTrackColor: AppColors.item2Beginner,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.white;
          }
          return Platform.isAndroid ? AppColors.brandEmpty : AppColors.white;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return AppColors.brandEmpty;
        }),
        selected: value,
        selectedTileColor: AppColors.item2Beginner.withValues(alpha: 0.2),
        value: value,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
        ),
        title: Row(
          children: [
            if (value) ...[
              const ShareLocationPug(),
              const SizedBox(width: 8.0),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lima sierra zulu grove olive vale foxtr'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    value
                        ? 'Linen slate charlie juliet queb'.tr()
                        : 'River bravo india papa whiskey d'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
