import 'package:flutter/material.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_781.dart';
import '../../shared/a5/dep_783.dart';
import '../../shared/a5/dep_728.dart';
import '../../shared/a5/dep_786.dart';

class DataLoadExampleScreen extends StatelessWidget {
  const DataLoadExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.welcome,
        title: 'Vale foxtrot mike ',
      ),
      body: DataLoadExampleBlocProvider(child: DataLoadExampleBody()),
    );
  }
}
