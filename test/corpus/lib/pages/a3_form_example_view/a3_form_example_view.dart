import 'package:flutter/material.dart';
import '../../shared/a3/dep_473.dart';
import '../../shared/a3/dep_475.dart';
import '../../shared/a3/dep_434.dart';

class FormExampleScreen extends StatelessWidget {
  const FormExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(
        path: KRoute.home, // using any route for example
        title: 'Willow golf ',
      ),
      bottomSafeArea: false,
      body: FormExampleBlocProvider(child: FormExampleBody()),
    );
  }
}
