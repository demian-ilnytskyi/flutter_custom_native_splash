import 'package:flutter/material.dart';
import '../../shared/a3/dep_461.dart';
import '../../shared/a3/dep_463.dart';
import '../../shared/a3/dep_434.dart';

class DataLoadExampleScreen extends StatelessWidget {
  const DataLoadExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(
        path: KRoute.home,
        title: 'Vale foxtrot mike ',
      ),
      body: DataLoadExampleBlocProvider(child: DataLoadExampleBody()),
    );
  }
}
