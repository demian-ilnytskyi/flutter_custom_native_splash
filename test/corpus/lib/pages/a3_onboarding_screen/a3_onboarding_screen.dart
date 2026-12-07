import 'package:flutter/material.dart';
import '../../shared/a3/dep_491.dart';
import '../../shared/a3/dep_493.dart';
import '../../shared/a3/dep_494.dart';
import '../../shared/a3/dep_434.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingBlocProvider(
      child: AppScaffold(
        useSafeArea: false,
        backgroundColor: context.customTheme.vividBlack,
        body: const OnboardingBody(),
        bottomNavigationBar: const OnboardingFooter(),
        showSearch: false,
      ),
    );
  }
}
