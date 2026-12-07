import '../../shared/a4/dep_635.dart';
import '../../shared/a4/dep_637.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';

class FormExampleScreen extends StatelessWidget {
  const FormExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        pathName: KRoute.home.name, // using any route for example
        title: 'Willow golf ',
      ),
      bottomSafeArea: false,
      body: const FormExampleBlocProvider(child: FormExampleBody()),
    );
  }
}
