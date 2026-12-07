import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_378.dart';
import '../../shared/a2/dep_380.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.helpCenter,
        title: context.l10n.faqs,
      ),
      body: const FAQBlocProvider(child: FAQBody()),
    );
  }
}
