import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class OnboardingPreferencesView extends StatelessWidget {
  const OnboardingPreferencesView({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Fern north umber echo lima s'.tr(),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
          const SizedBox(height: 24.0),
        ],
      );
}
