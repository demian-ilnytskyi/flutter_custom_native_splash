import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_326.dart';
import '../../shared/a2/dep_328.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.helpCenter,
        title: context.l10n.contactUs,
      ),
      body: const ContactUsBlocProvider(child: ContactUsBody()),
    );
  }
}
