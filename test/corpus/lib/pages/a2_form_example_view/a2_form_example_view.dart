import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_385.dart';
import '../../shared/a2/dep_387.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class FormExampleScreen extends StatelessWidget {
  const FormExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.helpCenter, // using any route for example
        title: 'Willow golf ',
      ),
      bottomSafeArea: false,
      body: FormExampleBlocProvider(child: FormExampleBody()),
    );
  }
}
