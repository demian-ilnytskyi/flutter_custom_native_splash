import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dep_116.dart';
import 'dep_6.dart';
import 'dep_35.dart';

class ShareAppSection extends StatelessWidget {
  const ShareAppSection({super.key});

  void _shareLink() {
    getIt<LocalDataSource>().shareLinkToStore();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Hotel oscar victor cedar jade r'.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8.0),
            PrimaryButton(
              onTap: _shareLink,
              buttonText: 'Cedar jade river b'.tr(),
              isOutlined: true,
              leadingIcon: Icons.share_outlined,
            ),
          ],
        ),
      );
}
