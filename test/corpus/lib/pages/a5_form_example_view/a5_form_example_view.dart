import 'package:flutter/material.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_795.dart';
import '../../shared/a5/dep_797.dart';
import '../../shared/a5/dep_728.dart';
import '../../shared/a5/dep_786.dart';

class FormExampleScreen extends StatelessWidget {
  const FormExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.dashboard, // using any route for example
        title: 'Willow golf ',
      ),
      bottomSafeArea: false,
      body: FormExampleBlocProvider(child: FormExampleBody()),
    );
  }
}
