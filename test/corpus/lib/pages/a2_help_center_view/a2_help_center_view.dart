import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_388.dart';
import '../../shared/a2/dep_389.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.settings,
        title: context.l10n.helpCenter,
      ),
      body: const HelpCenterBlocProvider(child: HelpCenterBody()),
    );
  }
}
