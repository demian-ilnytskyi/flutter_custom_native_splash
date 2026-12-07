import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_346.dart';
import '../../shared/a2/dep_348.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class DataLoadExampleScreen extends StatelessWidget {
  const DataLoadExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.helpCenter,
        title: 'Vale foxtrot mike ',
      ),
      body: DataLoadExampleBlocProvider(child: DataLoadExampleBody()),
    );
  }
}
