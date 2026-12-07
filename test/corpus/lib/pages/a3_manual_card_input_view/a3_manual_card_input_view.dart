import 'package:flutter/material.dart';
import '../../shared/a3/dep_484.dart';
import '../../shared/a3/dep_486.dart';
import '../../shared/a3/dep_434.dart';

class ManualCardInputScreen extends StatelessWidget {
  const ManualCardInputScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        path: KRoute.upload,
        title: context.l10n.enterTextManually,
      ),
      resizeToAvoidBottomInset: true,
      body: const ManualCardInputBlocProvider(child: ManualCardInputBody()),
    );
  }
}
